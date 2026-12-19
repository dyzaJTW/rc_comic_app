import 'package:flutter/material.dart';
import 'package:rc_comic_app/api_service.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/models/comment_model.dart';
import 'package:rc_comic_app/models/episode_model.dart';
import 'package:rc_comic_app/widgets/image_placeholder.dart';

/// Full-screen vertical Webtoon-style reader with tap-to-toggle overlay bars,
/// episode switching, and an interactive episode comments bottom sheet.
class ComicReaderScreen extends StatefulWidget {
  const ComicReaderScreen({
    super.key,
    required this.comic,
    required this.episode,
    this.episodes,
    this.onEpisodeRead,
  });

  final ComicModel comic;
  final EpisodeModel episode;
  final List<EpisodeModel>? episodes;
  final ValueChanged<String>? onEpisodeRead;

  @override
  State<ComicReaderScreen> createState() => _ComicReaderScreenState();
}

class _ComicReaderScreenState extends State<ComicReaderScreen> {
  static const List<double> _stripAspectRatios = [0.72, 0.80, 0.68, 0.75];

  final ApiService _apiService = const ApiService();
  late final ScrollController _scrollController;
  late final List<EpisodeModel> _episodes;
  late EpisodeModel _currentEpisode;

  final Map<String, List<CommentModel>> _commentsByEpisode = {};
  final Map<String, List<String>> _panelsByEpisode = {};
  final Set<String> _likedEpisodeIds = {};

  bool _showOverlays = true;
  bool _isLoadingPanels = true;
  String? _panelsError;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    final provided = widget.episodes;
    if (provided != null && provided.isNotEmpty) {
      _episodes = provided;
    } else {
      final fetched = DummyData.episodesForComic(widget.comic.id);
      _episodes = fetched.isNotEmpty ? fetched : [widget.episode];
    }
    _currentEpisode = widget.episode;
    _loadCommentsForEpisode(_currentEpisode.id);
    _loadPanels(_currentEpisode.id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DummyData.cacheComic(widget.comic);
      DummyData.markEpisodeRead(
        comicId: widget.comic.id,
        episodeId: _currentEpisode.id,
      );
      widget.onEpisodeRead?.call(_currentEpisode.id);
    });
  }

  Future<void> _loadPanels(String episodeId, {bool forceRefresh = false}) async {
    if (!forceRefresh && _panelsByEpisode.containsKey(episodeId)) {
      setState(() {
        _isLoadingPanels = false;
        _panelsError = null;
      });
      return;
    }

    if (!forceRefresh && _currentEpisode.panelImages.isNotEmpty) {
      setState(() {
        _panelsByEpisode[episodeId] = _currentEpisode.panelImages
            .whereType<String>()
            .toList();
        _isLoadingPanels = false;
        _panelsError = null;
      });
      return;
    }

    setState(() {
      _isLoadingPanels = true;
      _panelsError = null;
    });

    try {
      final panels = await _apiService.fetchChapterPanels(episodeId);
      if (!mounted || _currentEpisode.id != episodeId) return;
      setState(() {
        _panelsByEpisode[episodeId] = panels;
        _isLoadingPanels = false;
      });
    } catch (e) {
      if (!mounted || _currentEpisode.id != episodeId) return;
      setState(() {
        _panelsError = e.toString();
        _isLoadingPanels = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int get _currentEpisodeIndex {
    final index = _episodes.indexWhere((e) => e.id == _currentEpisode.id);
    return index >= 0 ? index : 0;
  }

  bool get _hasPreviousEpisode => _currentEpisodeIndex > 0;

  bool get _hasNextEpisode => _currentEpisodeIndex < _episodes.length - 1;

  List<String?> get _resolvedPanels {
    final cached = _panelsByEpisode[_currentEpisode.id];
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }
    if (_currentEpisode.panelImages.isNotEmpty) {
      return _currentEpisode.panelImages;
    }
    return const [null, null, null, null];
  }

  List<CommentModel> _loadCommentsForEpisode(String episodeId) {
    return _commentsByEpisode.putIfAbsent(
      episodeId,
      () => DummyData.commentsForEpisode(episodeId),
    );
  }

  void _selectEpisode(EpisodeModel episode) {
    if (episode.id == _currentEpisode.id) return;
    setState(() {
      _currentEpisode = episode;
      _loadCommentsForEpisode(episode.id);
    });
    _loadPanels(episode.id);
    DummyData.cacheComic(widget.comic);
    DummyData.markEpisodeRead(comicId: widget.comic.id, episodeId: episode.id);
    widget.onEpisodeRead?.call(episode.id);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _goToPreviousEpisode() {
    if (!_hasPreviousEpisode) return;
    _selectEpisode(_episodes[_currentEpisodeIndex - 1]);
  }

  void _goToNextEpisode() {
    if (!_hasNextEpisode) return;
    _selectEpisode(_episodes[_currentEpisodeIndex + 1]);
  }

  void _toggleOverlays() {
    setState(() => _showOverlays = !_showOverlays);
  }

  void _toggleLike() {
    setState(() {
      if (_likedEpisodeIds.contains(_currentEpisode.id)) {
        _likedEpisodeIds.remove(_currentEpisode.id);
      } else {
        _likedEpisodeIds.add(_currentEpisode.id);
      }
    });
  }

  void _openEpisodeSelectorSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.border),
      ),
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.62;
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Episode',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${_episodes.length} episodes',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.border, height: 1),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: _episodes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final ep = _episodes[index];
                      final isCurrent = ep.id == _currentEpisode.id;
                      return Material(
                        color: isCurrent
                            ? AppColors.primary.withValues(alpha: 0.14)
                            : AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isCurrent
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          dense: true,
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _selectEpisode(ep);
                          },
                          leading: ImagePlaceholder(
                            imagePath: ep.thumbnailUrl,
                            width: 42,
                            height: 42,
                            borderRadius: 6,
                            iconSize: 18,
                          ),
                          title: Text(
                            'Ep. ${ep.episodeNumber} — ${ep.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isCurrent
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          trailing: isCurrent
                              ? const Icon(
                                  Icons.play_circle_filled_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                )
                              : const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.textSecondary,
                                  size: 20,
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCommentsSheet() {
    final episodeId = _currentEpisode.id;
    final episodeLabel =
        'Ep. ${_currentEpisode.episodeNumber} • ${_currentEpisode.title}';
    final existing = _loadCommentsForEpisode(episodeId);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.border),
      ),
      builder: (_) => _EpisodeCommentsSheet(
        comicId: widget.comic.id,
        episodeId: episodeId,
        episodeLabel: episodeLabel,
        comments: existing,
        onCommentAdded: (newComment) {
          setState(() {
            _commentsByEpisode[episodeId] = [...existing, newComment];
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final panels = _resolvedPanels;
    final episodeComments = _loadCommentsForEpisode(_currentEpisode.id);
    final displayCommentCount =
        _currentEpisode.commentCount > episodeComments.length
        ? _currentEpisode.commentCount
        : episodeComments.length;
    final isLiked = _likedEpisodeIds.contains(_currentEpisode.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          GestureDetector(
            onTap: _toggleOverlays,
            behavior: HitTestBehavior.opaque,
            child: _isLoadingPanels
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _panelsError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 38,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Gagal memuat panel chapter',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _panelsError!,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _loadPanels(
                                _currentEpisode.id,
                                forceRefresh: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.background,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : RefreshIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    onRefresh: () =>
                        _loadPanels(_currentEpisode.id, forceRefresh: true),
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: panels.length + 1,
                      itemBuilder: (context, index) {
                        if (index == panels.length) {
                          return _ReaderEndFooter(
                            episode: _currentEpisode,
                            hasPrevious: _hasPreviousEpisode,
                            hasNext: _hasNextEpisode,
                            commentCount: displayCommentCount,
                            onPrevious: _goToPreviousEpisode,
                            onNext: _goToNextEpisode,
                            onOpenComments: _openCommentsSheet,
                          );
                        }

                        final aspectRatio =
                            _stripAspectRatios[index %
                                _stripAspectRatios.length];
                        final panelUrl = panels[index]?.trim();

                        Widget buildFallback() {
                          return ImagePlaceholder(
                            aspectRatio: aspectRatio,
                            borderRadius: 0,
                            backgroundColor: AppColors.placeholderFill,
                            borderColor: AppColors.border.withValues(
                              alpha: 0.45,
                            ),
                            iconSize: 44,
                            iconColor: AppColors.textPrimary.withValues(
                              alpha: 0.22,
                            ),
                          );
                        }

                        if (panelUrl == null || panelUrl.isEmpty) {
                          return buildFallback();
                        }

                        return Image.network(
                          panelUrl,
                          width: double.infinity,
                          fit: BoxFit.fitWidth,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) {
                              return child;
                            }
                            return AspectRatio(
                              aspectRatio: aspectRatio,
                              child: Container(
                                color: AppColors.placeholderFill,
                                alignment: Alignment.center,
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              buildFallback(),
                        );
                      },
                    ),
                  ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_showOverlays,
              child: AnimatedSlide(
                offset: _showOverlays ? Offset.zero : const Offset(0, -1),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: _showOverlays ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: _ReaderTopBar(
                    comicTitle: widget.comic.title,
                    episode: _currentEpisode,
                    isLiked: isLiked,
                    onBack: () => Navigator.of(context).pop(),
                    onToggleLike: _toggleLike,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_showOverlays,
              child: AnimatedSlide(
                offset: _showOverlays ? Offset.zero : const Offset(0, 1),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: _showOverlays ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: _ReaderBottomBar(
                    episode: _currentEpisode,
                    commentCount: displayCommentCount,
                    hasPrevious: _hasPreviousEpisode,
                    hasNext: _hasNextEpisode,
                    onPrevious: _goToPreviousEpisode,
                    onNext: _goToNextEpisode,
                    onSelectEpisode: _openEpisodeSelectorSheet,
                    onOpenComments: _openCommentsSheet,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.comicTitle,
    required this.episode,
    required this.isLiked,
    required this.onBack,
    required this.onToggleLike,
  });

  final String comicTitle;
  final EpisodeModel episode;
  final bool isLiked;
  final VoidCallback onBack;
  final VoidCallback onToggleLike;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        border: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ep. ${episode.episodeNumber} — ${episode.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      comicTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isLiked ? 'Unlike episode' : 'Like episode',
                onPressed: onToggleLike,
                icon: Icon(
                  isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isLiked ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderBottomBar extends StatelessWidget {
  const _ReaderBottomBar({
    required this.episode,
    required this.commentCount,
    required this.hasPrevious,
    required this.hasNext,
    required this.onPrevious,
    required this.onNext,
    required this.onSelectEpisode,
    required this.onOpenComments,
  });

  final EpisodeModel episode;
  final int commentCount;
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSelectEpisode;
  final VoidCallback onOpenComments;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _BarNavButton(
                icon: Icons.chevron_left_rounded,
                label: 'Prev',
                enabled: hasPrevious,
                onTap: onPrevious,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Material(
                  color: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onSelectEpisode,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Ep. ${episode.episodeNumber}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_up_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Material(
                color: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: const BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onOpenComments,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$commentCount',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _BarNavButton(
                icon: Icons.chevron_right_rounded,
                label: 'Next',
                enabled: hasNext,
                isPrimary: true,
                iconTrailing: true,
                onTap: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarNavButton extends StatelessWidget {
  const _BarNavButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.isPrimary = false,
    this.iconTrailing = false,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool iconTrailing;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = !enabled
        ? AppColors.background.withValues(alpha: 0.45)
        : isPrimary
        ? AppColors.primary
        : AppColors.background;
    final foregroundColor = !enabled
        ? AppColors.textSecondary.withValues(alpha: 0.45)
        : isPrimary
        ? AppColors.background
        : AppColors.textPrimary;

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: isPrimary && enabled
            ? BorderSide.none
            : BorderSide(
                color: enabled
                    ? AppColors.border
                    : AppColors.border.withValues(alpha: 0.4),
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!iconTrailing) ...[
                Icon(icon, size: 17, color: foregroundColor),
                const SizedBox(width: 2),
              ],
              Text(
                label,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (iconTrailing) ...[
                const SizedBox(width: 2),
                Icon(icon, size: 17, color: foregroundColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderEndFooter extends StatelessWidget {
  const _ReaderEndFooter({
    required this.episode,
    required this.hasPrevious,
    required this.hasNext,
    required this.commentCount,
    required this.onPrevious,
    required this.onNext,
    required this.onOpenComments,
  });

  final EpisodeModel episode;
  final bool hasPrevious;
  final bool hasNext;
  final int commentCount;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onOpenComments;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 108),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              'End of Ep. ${episode.episodeNumber}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              episode.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: hasPrevious ? onPrevious : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      disabledForegroundColor: AppColors.textSecondary
                          .withValues(alpha: 0.45),
                      side: BorderSide(
                        color: hasPrevious
                            ? AppColors.border
                            : AppColors.border.withValues(alpha: 0.4),
                      ),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: hasNext ? onNext : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      disabledBackgroundColor: AppColors.placeholderFill,
                      disabledForegroundColor: AppColors.textSecondary
                          .withValues(alpha: 0.45),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.chevron_right_rounded, size: 18),
                    label: Text(hasNext ? 'Next Episode' : 'Latest Ep'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onOpenComments,
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                label: Text('View Episode Comments ($commentCount)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EpisodeCommentsSheet extends StatefulWidget {
  const _EpisodeCommentsSheet({
    required this.comicId,
    required this.episodeId,
    required this.episodeLabel,
    required this.comments,
    required this.onCommentAdded,
  });

  final String comicId;
  final String episodeId;
  final String episodeLabel;
  final List<CommentModel> comments;
  final ValueChanged<CommentModel> onCommentAdded;

  @override
  State<_EpisodeCommentsSheet> createState() => _EpisodeCommentsSheetState();
}

class _EpisodeCommentsSheetState extends State<_EpisodeCommentsSheet> {
  late final TextEditingController _commentController;
  late final ScrollController _commentsScrollController;
  late List<CommentModel> _comments;
  final Set<String> _likedCommentIds = {};
  final Set<String> _revealedSpoilerIds = {};

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _commentsScrollController = ScrollController();
    _comments = List<CommentModel>.from(widget.comments);
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentsScrollController.dispose();
    super.dispose();
  }

  void _submitComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final newComment = DummyData.addUserComment(
      comicId: widget.comicId,
      episodeId: widget.episodeId,
      content: text,
    );

    setState(() {
      _comments = [..._comments, newComment];
      _commentController.clear();
    });
    widget.onCommentAdded(newComment);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_commentsScrollController.hasClients) {
        _commentsScrollController.animateTo(
          _commentsScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  static String _formatTimestamp(DateTime dateTime) {
    const months = [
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
    final now = DateTime.now();
    if (dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day) {
      return 'Just now';
    }
    return '${months[dateTime.month - 1]} ${dateTime.day}';
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Comments (${_comments.length})',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.episodeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close comments',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),
              Flexible(
                child: _comments.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 36,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.forum_outlined,
                              size: 32,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No comments yet',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Be the first to share your reaction to this episode.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: _commentsScrollController,
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: _comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final comment = _comments[index];
                          final isLiked = _likedCommentIds.contains(comment.id);
                          final isRevealed = _revealedSpoilerIds.contains(
                            comment.id,
                          );
                          final effectiveLikes =
                              comment.likeCount + (isLiked ? 1 : 0);

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor:
                                          AppColors.placeholderFill,
                                      child: Text(
                                        comment.username.isNotEmpty
                                            ? comment.username[0].toUpperCase()
                                            : 'R',
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              comment.username,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          if (comment.isTopComment) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.16),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'TOP',
                                                style: TextStyle(
                                                  color: AppColors.primary,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Text(
                                      _formatTimestamp(comment.createdAt),
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (comment.isSpoiler && !isRevealed)
                                  GestureDetector(
                                    onTap: () {
                                      setState(
                                        () =>
                                            _revealedSpoilerIds.add(comment.id),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.visibility_off_outlined,
                                            size: 15,
                                            color: AppColors.primary,
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Spoiler hidden • Tap to reveal',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    comment.content,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                      height: 1.4,
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          if (isLiked) {
                                            _likedCommentIds.remove(comment.id);
                                          } else {
                                            _likedCommentIds.add(comment.id);
                                          }
                                        });
                                      },
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isLiked
                                                  ? Icons.thumb_up_rounded
                                                  : Icons.thumb_up_outlined,
                                              size: 14,
                                              color: isLiked
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '$effectiveLikes',
                                              style: TextStyle(
                                                color: isLiked
                                                    ? AppColors.primary
                                                    : AppColors.textSecondary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitComment(),
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          hintStyle: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13.5,
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _submitComment,
                        child: const SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.send_rounded,
                            size: 19,
                            color: AppColors.background,
                          ),
                        ),
                      ),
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
