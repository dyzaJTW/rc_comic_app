import 'package:flutter/material.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/models/episode_model.dart';
import 'package:rc_comic_app/screens/comic_detail_screen.dart';
import 'package:rc_comic_app/screens/comic_reader_screen.dart';
import 'package:rc_comic_app/widgets/image_placeholder.dart';

/// Personal library screen with custom Bookmarked / Reading History tabs
/// and direct resume navigation.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _selectedTabIndex = 0;
  ScaffoldMessengerState? _scaffoldMessenger;

  @override
  void initState() {
    super.initState();
    DummyData.bookmarkedIds.addListener(_handleBookmarksChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    DummyData.bookmarkedIds.removeListener(_handleBookmarksChanged);
    _scaffoldMessenger?.removeCurrentSnackBar();
    _scaffoldMessenger?.clearSnackBars();
    super.dispose();
  }

  void _handleBookmarksChanged() {
    if (DummyData.bookmarkedIds.value.isEmpty) {
      _scaffoldMessenger?.removeCurrentSnackBar();
      _scaffoldMessenger?.clearSnackBars();
    }
  }

  List<ComicModel> _bookmarkedComicsFrom(Set<String> bookmarkedIds) {
    return DummyData.comics
        .where((comic) => bookmarkedIds.contains(comic.id))
        .toList();
  }

  List<ComicModel> _historyComicsFrom(List<String> readComicIds) {
    final comicsById = {for (final comic in DummyData.comics) comic.id: comic};
    return readComicIds
        .map((id) => comicsById[id])
        .whereType<ComicModel>()
        .toList();
  }

  _LibraryProgress _progressForComic(ComicModel comic) {
    final episodes = DummyData.episodesForComic(comic.id);
    if (episodes.isEmpty) {
      return _LibraryProgress(
        episodes: const [],
        resumeEpisode: null,
        progressLabel: '${comic.episodeCount} Episodes • Not started',
        progressValue: 0.0,
      );
    }

    final lastEpisodeId = DummyData.lastReadEpisodeByComic[comic.id];
    EpisodeModel? lastRead;
    if (lastEpisodeId != null) {
      for (final ep in episodes) {
        if (ep.id == lastEpisodeId) {
          lastRead = ep;
          break;
        }
      }
    }

    final readEpisodes = episodes.where((e) => e.isRead).toList();
    lastRead ??= readEpisodes.isNotEmpty ? readEpisodes.last : null;

    if (lastRead == null) {
      final first = episodes.first;
      return _LibraryProgress(
        episodes: episodes,
        resumeEpisode: first,
        progressLabel: 'Up next: Ep. ${first.episodeNumber} • ${first.title}',
        progressValue: 0.12,
      );
    }

    EpisodeModel resumeTarget = lastRead;
    for (final ep in episodes) {
      if (ep.episodeNumber > lastRead.episodeNumber && !ep.isLocked) {
        resumeTarget = ep;
        break;
      }
    }

    final readCount = episodes
        .where((e) => e.episodeNumber <= lastRead!.episodeNumber)
        .length;
    final ratio = (readCount / episodes.length).clamp(0.15, 1.0);

    return _LibraryProgress(
      episodes: episodes,
      resumeEpisode: resumeTarget,
      progressLabel:
          'Last read: Ep. ${lastRead.episodeNumber} of ${episodes.length}',
      progressValue: ratio,
    );
  }

  void _openComicDetail(ComicModel comic) {
    _scaffoldMessenger?.removeCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ComicDetailScreen(comic: comic)),
    );
  }

  void _continueReading(ComicModel comic, _LibraryProgress progress) {
    final target = progress.resumeEpisode;
    if (target == null) {
      _openComicDetail(comic);
      return;
    }

    _scaffoldMessenger?.removeCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComicReaderScreen(
          comic: comic,
          episode: target,
          episodes: progress.episodes,
        ),
      ),
    );
  }

  void _removeBookmark(ComicModel comic) {
    final messenger = _scaffoldMessenger ?? ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.clearSnackBars();

    DummyData.removeBookmark(comic.id);

    // Do not spawn a lingering Undo snackbar if the list is now completely empty.
    if (DummyData.bookmarkedIds.value.isEmpty) {
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Removed ${comic.title} from bookmarks',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppColors.primary,
          onPressed: () {
            DummyData.addBookmark(comic.id);
            messenger.removeCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<Set<String>>(
          valueListenable: DummyData.bookmarkedIds,
          builder: (context, bookmarkedIds, _) {
            return ValueListenableBuilder<List<String>>(
              valueListenable: DummyData.readComicIds,
              builder: (context, readComicIds, _) {
                final bookmarkedComics = _bookmarkedComicsFrom(bookmarkedIds);
                final historyComics = _historyComicsFrom(readComicIds);
                final activeComics = _selectedTabIndex == 0
                    ? bookmarkedComics
                    : historyComics;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'My Library',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Container(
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
                              '${activeComics.length} series',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _LibraryTabBar(
                      selectedIndex: _selectedTabIndex,
                      onSelectTab: (index) {
                        _scaffoldMessenger?.removeCurrentSnackBar();
                        _scaffoldMessenger?.clearSnackBars();
                        setState(() => _selectedTabIndex = index);
                      },
                    ),
                    Expanded(
                      child: activeComics.isEmpty
                          ? _EmptyLibraryState(
                              isBookmarksTab: _selectedTabIndex == 0,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                24,
                              ),
                              itemCount: activeComics.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final comic = activeComics[index];
                                final progress = _progressForComic(comic);
                                return _LibraryComicCard(
                                  comic: comic,
                                  progress: progress,
                                  showBookmarkRemove: _selectedTabIndex == 0,
                                  onTap: () => _openComicDetail(comic),
                                  onContinueTap: () =>
                                      _continueReading(comic, progress),
                                  onRemoveBookmark: () =>
                                      _removeBookmark(comic),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _LibraryTabBar extends StatelessWidget {
  const _LibraryTabBar({
    required this.selectedIndex,
    required this.onSelectTab,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          _TabButton(
            label: 'Bookmarked',
            isSelected: selectedIndex == 0,
            onTap: () => onSelectTab(0),
          ),
          _TabButton(
            label: 'Reading History',
            isSelected: selectedIndex == 1,
            onTap: () => onSelectTab(1),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _LibraryComicCard extends StatelessWidget {
  const _LibraryComicCard({
    required this.comic,
    required this.progress,
    required this.showBookmarkRemove,
    required this.onTap,
    required this.onContinueTap,
    required this.onRemoveBookmark,
  });

  final ComicModel comic;
  final _LibraryProgress progress;
  final bool showBookmarkRemove;
  final VoidCallback onTap;
  final VoidCallback onContinueTap;
  final VoidCallback onRemoveBookmark;

  @override
  Widget build(BuildContext context) {
    final primaryGenre = comic.genres.isNotEmpty
        ? comic.genres.first
        : comic.status;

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
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImagePlaceholder(
                imagePath: comic.coverImage,
                width: 78,
                height: 104,
                borderRadius: 8,
                backgroundColor: const Color(0xFF1C1B1B),
                borderColor: AppColors.border,
                iconSize: 24,
                iconColor: AppColors.textPrimary.withValues(alpha: 0.3),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                comic.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${comic.author} • $primaryGenre',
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
                        if (showBookmarkRemove)
                          IconButton(
                            tooltip: 'Remove bookmark',
                            onPressed: onRemoveBookmark,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            icon: const Icon(
                              Icons.bookmark_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      progress.progressLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        height: 5,
                        width: double.infinity,
                        child: Stack(
                          children: [
                            Container(color: AppColors.placeholderFill),
                            FractionallySizedBox(
                              widthFactor: progress.progressValue,
                              child: Container(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        height: 34,
                        child: ElevatedButton.icon(
                          onPressed: onContinueTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 16),
                          label: const Text('Continue'),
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

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState({required this.isBookmarksTab});

  final bool isBookmarksTab;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isBookmarksTab
                    ? Icons.bookmarks_outlined
                    : Icons.history_rounded,
                size: 36,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(
                isBookmarksTab
                    ? 'No bookmarked series'
                    : 'No reading history yet',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isBookmarksTab
                    ? 'Bookmark comics from Home or Explore to find them quickly here.'
                    : 'Open any episode to start building your reading history.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryProgress {
  const _LibraryProgress({
    required this.episodes,
    required this.resumeEpisode,
    required this.progressLabel,
    required this.progressValue,
  });

  final List<EpisodeModel> episodes;
  final EpisodeModel? resumeEpisode;
  final String progressLabel;
  final double progressValue;
}
