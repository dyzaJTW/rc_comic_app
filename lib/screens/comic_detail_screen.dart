import 'package:flutter/material.dart';
import 'package:rc_comic_app/api_service.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/models/episode_model.dart';
import 'package:rc_comic_app/screens/comic_reader_screen.dart';
import 'package:rc_comic_app/widgets/image_placeholder.dart';

/// Displays detailed information, synopsis, and episode list for a comic series.
class ComicDetailScreen extends StatefulWidget {
  const ComicDetailScreen({
    super.key,
    required this.comic,
  });

  final ComicModel comic;

  @override
  State<ComicDetailScreen> createState() => _ComicDetailScreenState();
}

class _ComicDetailScreenState extends State<ComicDetailScreen> {
  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final ApiService _apiService = const ApiService();
  List<EpisodeModel> _episodes = [];
  final Set<String> _readEpisodeIds = {};

  ScaffoldMessengerState? _scaffoldMessenger;
  bool _isLoadingEpisodes = true;
  String? _episodesError;
  bool _isSynopsisExpanded = false;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _loadEpisodes();
  }

  Future<void> _loadEpisodes() async {
    setState(() {
      _isLoadingEpisodes = true;
      _episodesError = null;
    });

    try {
      final episodes = await _apiService.fetchEpisodes(widget.comic.id);
      if (!mounted) return;
      setState(() {
        _episodes = episodes;
        _readEpisodeIds.addAll(
          episodes.where((e) => e.isRead).map((e) => e.id),
        );
        _isLoadingEpisodes = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _episodesError = e.toString();
        _isLoadingEpisodes = false;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    _scaffoldMessenger?.clearSnackBars();
    super.dispose();
  }

  bool get _hasStartedReading => _readEpisodeIds.isNotEmpty;

  EpisodeModel? get _targetPrimaryEpisode {
    if (_episodes.isEmpty) return null;
    if (!_hasStartedReading) {
      return _episodes.first;
    }

    for (final episode in _episodes) {
      if (!_readEpisodeIds.contains(episode.id) && !episode.isLocked) {
        return episode;
      }
    }

    for (final episode in _episodes.reversed) {
      if (_readEpisodeIds.contains(episode.id)) {
        return episode;
      }
    }

    return _episodes.first;
  }

  List<EpisodeModel> get _displayedEpisodes {
    if (_sortAscending) return _episodes;
    return _episodes.reversed.toList();
  }

  int get _totalLikes {
    final episodeLikes = _episodes.fold<int>(
      0,
      (sum, episode) => sum + episode.likeCount,
    );
    return episodeLikes > 0 ? episodeLikes : widget.comic.subscriberCount;
  }

  void _openEpisodeReader(EpisodeModel episode) {
    DummyData.cacheComic(widget.comic);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComicReaderScreen(
          comic: widget.comic,
          episode: episode,
          episodes: _episodes,
          onEpisodeRead: (episodeId) {
            if (!mounted) return;
            setState(() {
              _readEpisodeIds.add(episodeId);
            });
          },
        ),
      ),
    );
  }

  void _showFeedback(String message) {
    final messenger = _scaffoldMessenger ?? ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  static String _formatCompactCount(int value) {
    if (value >= 1000000) {
      final formatted = (value / 1000000).toStringAsFixed(1);
      return '${formatted.endsWith('.0') ? formatted.substring(0, formatted.length - 2) : formatted}M';
    }
    if (value >= 1000) {
      final formatted = (value / 1000).toStringAsFixed(1);
      return '${formatted.endsWith('.0') ? formatted.substring(0, formatted.length - 2) : formatted}K';
    }
    return value.toString();
  }

  static String _formatDate(DateTime date) {
    final month = _monthNames[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final comic = widget.comic;
    final displayedEpisodes = _displayedEpisodes;
    final primaryEpisode = _targetPrimaryEpisode;
    final primaryGenre =
        comic.genres.isNotEmpty ? comic.genres.first : comic.status;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _loadEpisodes,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<Set<String>>(
              valueListenable: DummyData.bookmarkedIds,
              builder: (context, bookmarkedIds, _) {
                final isBookmarked = bookmarkedIds.contains(comic.id);
                return _BannerHeader(
                  imagePath: comic.bannerImage ?? comic.coverImage,
                  isBookmarked: isBookmarked,
                  onBackTap: () => Navigator.of(context).pop(),
                  onBookmarkTap: () {
                    DummyData.cacheComic(widget.comic);
                    DummyData.toggleBookmark(comic.id);
                    final nowBookmarked = DummyData.isBookmarked(comic.id);
                    _showFeedback(
                      nowBookmarked
                          ? 'Added ${comic.title} to bookmarks'
                          : 'Removed ${comic.title} from bookmarks',
                    );
                  },
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          primaryGenre,
                          style: const TextStyle(
                            color: AppColors.background,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      ...comic.genres.skip(1).map(
                            (genre) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                genre,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    comic.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'by ${comic.author}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _StatsRow(
                    rating: comic.rating,
                    viewsLabel: '${_formatCompactCount(comic.viewCount)} Views',
                    likesLabel: '${_formatCompactCount(_totalLikes)} Likes',
                  ),
                  const SizedBox(height: 16),
                  _SynopsisCard(
                    synopsis: comic.synopsis,
                    isExpanded: _isSynopsisExpanded,
                    onToggle: () {
                      setState(
                        () => _isSynopsisExpanded = !_isSynopsisExpanded,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingEpisodes
                          ? null
                          : primaryEpisode == null
                              ? () => _showFeedback('No episodes available yet')
                              : () => _openEpisodeReader(primaryEpisode),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      label: Text(
                        _hasStartedReading
                            ? 'Continue Reading'
                            : 'Read First Episode',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Episodes',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '${_episodes.length}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_episodes.length > 1)
                        Material(
                          color: AppColors.surface,
                          shape: const StadiumBorder(
                            side: BorderSide(color: AppColors.border),
                          ),
                          child: InkWell(
                            onTap: () {
                              setState(
                                () => _sortAscending = !_sortAscending,
                              );
                            },
                            customBorder: const StadiumBorder(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.swap_vert_rounded,
                                    size: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _sortAscending ? 'Oldest' : 'Newest',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_isLoadingEpisodes)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 36),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (_episodesError != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 32,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Gagal memuat daftar episode',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _episodesError!,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _loadEpisodes,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                              shape: const StadiumBorder(),
                            ),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  else if (displayedEpisodes.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 32,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Episodes coming soon',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Bookmark this series to get notified when Chapter 1 drops.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: displayedEpisodes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final episode = displayedEpisodes[index];
                        final isRead = _readEpisodeIds.contains(episode.id);
                        return _EpisodeCard(
                          episode: episode,
                          isRead: isRead,
                          dateLabel: _formatDate(episode.publishedAt),
                          likesLabel: _formatCompactCount(episode.likeCount),
                          onTap: () => _openEpisodeReader(episode),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _BannerHeader extends StatelessWidget {
  const _BannerHeader({
    required this.imagePath,
    required this.isBookmarked,
    required this.onBackTap,
    required this.onBookmarkTap,
  });

  final String? imagePath;
  final bool isBookmarked;
  final VoidCallback onBackTap;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 270,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImagePlaceholder(
            imagePath: imagePath,
            borderRadius: 0,
            backgroundColor: const Color(0xFF1C1B1B),
            borderColor: AppColors.border,
            iconSize: 48,
            iconColor: AppColors.textPrimary.withValues(alpha: 0.28),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0.45),
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.78),
                    AppColors.background,
                  ],
                  stops: const [0.0, 0.35, 0.78, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircularOverlayButton(
                      tooltip: 'Back',
                      icon: Icons.arrow_back_rounded,
                      onTap: onBackTap,
                    ),
                    _CircularOverlayButton(
                      tooltip:
                          isBookmarked ? 'Remove bookmark' : 'Bookmark series',
                      icon: isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      iconColor: isBookmarked
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      borderColor: isBookmarked
                          ? AppColors.primary.withValues(alpha: 0.65)
                          : AppColors.border,
                      onTap: onBookmarkTap,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularOverlayButton extends StatelessWidget {
  const _CircularOverlayButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textPrimary,
    this.borderColor = AppColors.border,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.background.withValues(alpha: 0.76),
        shape: CircleBorder(
          side: BorderSide(color: borderColor, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.rating,
    required this.viewsLabel,
    required this.likesLabel,
  });

  final double rating;
  final String viewsLabel;
  final String likesLabel;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.star_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Text(
          '•',
          style: TextStyle(color: AppColors.border, fontSize: 14),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.visibility_outlined,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              viewsLabel,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const Text(
          '•',
          style: TextStyle(color: AppColors.border, fontSize: 14),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_rounded,
              size: 15,
              color: AppColors.primary,
            ),
            const SizedBox(width: 5),
            Text(
              likesLabel,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SynopsisCard extends StatelessWidget {
  const _SynopsisCard({
    required this.synopsis,
    required this.isExpanded,
    required this.onToggle,
  });

  final String synopsis;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: Text(
              synopsis,
              maxLines: isExpanded ? null : 2,
              overflow:
                  isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isExpanded ? 'Show Less' : 'Read More',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  const _EpisodeCard({
    required this.episode,
    required this.isRead,
    required this.dateLabel,
    required this.likesLabel,
    required this.onTap,
  });

  final EpisodeModel episode;
  final bool isRead;
  final String dateLabel;
  final String likesLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ImagePlaceholder(
                imagePath: episode.thumbnailUrl,
                width: 64,
                height: 64,
                borderRadius: 8,
                backgroundColor: const Color(0xFF1C1B1B),
                borderColor: AppColors.border,
                iconSize: 22,
                iconColor: AppColors.textPrimary.withValues(alpha: 0.3),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Ep. ${episode.episodeNumber}',
                          style: TextStyle(
                            color: isRead
                                ? AppColors.textSecondary
                                : AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (episode.isLocked) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 13,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      episode.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isRead
                            ? AppColors.textPrimary.withValues(alpha: 0.72)
                            : AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.favorite_rounded,
                          size: 12,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          likesLabel,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (isRead)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Read',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Unread',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
