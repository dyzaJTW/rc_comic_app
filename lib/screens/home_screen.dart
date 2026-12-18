import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/screens/comic_detail_screen.dart';
import 'package:rc_comic_app/widgets/image_placeholder.dart';

/// Main Home discovery screen featuring the RC pink app bar, hero carousel,
/// genre filter chips, continue-reading rail, and daily updates grid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _categories = [
    'All',
    'Action',
    'Fantasy',
    'Romance',
    'Comedy',
    'Horror',
  ];

  late final PageController _heroController;
  late final List<ComicModel> _featuredComics;
  late final List<_ContinueReadingItem> _continueReadingItems;

  int _currentHeroIndex = 0;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _heroController = PageController();
    _featuredComics =
        DummyData.comics.where((comic) => comic.isFeatured).toList();
    _continueReadingItems = _buildContinueReadingItems();
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  List<_ContinueReadingItem> _buildContinueReadingItems() {
    final items = <_ContinueReadingItem>[];
    for (final comic in DummyData.comics) {
      final episodes = DummyData.episodesForComic(comic.id);
      if (episodes.isEmpty) continue;

      final readCount = episodes.where((e) => e.isRead).length;
      final lastChapterNumber =
          readCount > 0 ? episodes[readCount - 1].episodeNumber : episodes.first.episodeNumber;
      final progress = readCount > 0
          ? (readCount / episodes.length).clamp(0.15, 1.0)
          : 0.25;

      items.add(
        _ContinueReadingItem(
          comic: comic,
          chapterLabel: 'Ch. $lastChapterNumber',
          progress: progress,
        ),
      );
    }
    return items;
  }

  List<ComicModel> get _filteredComics {
    if (_selectedCategory == 'All') {
      return DummyData.comics;
    }
    final query = _selectedCategory.toLowerCase();
    return DummyData.comics
        .where(
          (comic) => comic.genres.any(
            (genre) => genre.toLowerCase().contains(query),
          ),
        )
        .toList();
  }

  void _openComicDetail(ComicModel comic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComicDetailScreen(comic: comic),
      ),
    );
  }

  void _showPlaceholderFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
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

  @override
  Widget build(BuildContext context) {
    final filteredComics = _filteredComics;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildTopAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_featuredComics.isNotEmpty) ...[
              _FeaturedHeroCarousel(
                comics: _featuredComics,
                controller: _heroController,
                currentIndex: _currentHeroIndex,
                onPageChanged: (index) {
                  setState(() => _currentHeroIndex = index);
                },
                onDotTap: (index) {
                  _heroController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                  );
                },
                onReadNowTap: _openComicDetail,
              ),
              const SizedBox(height: 20),
            ],
            _CategoryFilterBar(
              categories: _categories,
              selectedCategory: _selectedCategory,
              onSelected: (category) {
                setState(() => _selectedCategory = category);
              },
            ),
            if (_continueReadingItems.isNotEmpty) ...[
              const SizedBox(height: 24),
              _SectionHeader(
                title: 'Continue Reading',
                trailingActionLabel: 'See all',
                onTrailingTap: () {
                  _showPlaceholderFeedback('Reading history coming soon');
                },
              ),
              const SizedBox(height: 12),
              _ContinueReadingList(
                items: _continueReadingItems,
                onItemTap: (item) => _openComicDetail(item.comic),
              ),
            ],
            const SizedBox(height: 24),
            const _SectionHeader(
              title: 'Daily Updates',
              trailingLabel: 'Popular',
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: filteredComics.isEmpty
                  ? _EmptyCategoryCard(
                      category: _selectedCategory,
                      onReset: () {
                        setState(() => _selectedCategory = 'All');
                      },
                    )
                  : _DailyUpdatesGrid(
                      comics: filteredComics,
                      onComicTap: _openComicDetail,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.background,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      automaticallyImplyLeading: false,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        tooltip: 'Search comics',
        onPressed: () => _showPlaceholderFeedback('Search coming soon'),
        icon: const Icon(
          Icons.search_rounded,
          color: AppColors.background,
          size: 24,
        ),
      ),
      title: Image.asset(
        'assets/images/rc_logo.png',
        height: 38,
        fit: BoxFit.contain,
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => _showPlaceholderFeedback('No new notifications'),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.background,
                size: 24,
              ),
              Positioned(
                top: 1,
                right: 1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class _FeaturedHeroCarousel extends StatelessWidget {
  const _FeaturedHeroCarousel({
    required this.comics,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    required this.onDotTap,
    required this.onReadNowTap,
  });

  final List<ComicModel> comics;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onDotTap;
  final ValueChanged<ComicModel> onReadNowTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 276,
        child: PageView.builder(
          controller: controller,
          itemCount: comics.length,
          onPageChanged: onPageChanged,
          itemBuilder: (context, index) {
            final comic = comics[index];
            final genreLabel =
                comic.genres.isNotEmpty ? comic.genres.first : 'Featured';

            return GestureDetector(
              onTap: () => onReadNowTap(comic),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                fit: StackFit.expand,
                children: [
                  ImagePlaceholder(
                    imagePath: comic.bannerImage ?? comic.coverImage,
                    borderRadius: 20,
                    backgroundColor: const Color(0xFF1C1B1B),
                    borderColor: AppColors.border,
                    iconSize: 42,
                    iconColor: AppColors.textPrimary.withValues(alpha: 0.28),
                  ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppColors.background.withValues(alpha: 0.72),
                            AppColors.background,
                          ],
                          stops: const [0.18, 0.62, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                genreLabel,
                                style: const TextStyle(
                                  color: AppColors.background,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(comics.length, (dotIdx) {
                                final isActive = dotIdx == currentIndex;
                                return GestureDetector(
                                  onTap: () => onDotTap(dotIdx),
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                      vertical: 6,
                                    ),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      width: isActive ? 20 : 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? AppColors.primary
                                            : AppColors.textPrimary
                                                .withValues(alpha: 0.4),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          comic.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          comic.synopsis,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary.withValues(alpha: 0.9),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => onReadNowTap(comic),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Read Now'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return Material(
            color: isSelected ? AppColors.primary : AppColors.background,
            shape: StadiumBorder(
              side: isSelected
                  ? BorderSide.none
                  : BorderSide(
                      color: AppColors.textPrimary.withValues(alpha: 0.3),
                      width: 1,
                    ),
            ),
            child: InkWell(
              onTap: () => onSelected(category),
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Center(
                  child: Text(
                    category,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.background
                          : AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailingActionLabel,
    this.onTrailingTap,
    this.trailingLabel,
  });

  final String title;
  final String? trailingActionLabel;
  final VoidCallback? onTrailingTap;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          if (trailingActionLabel != null)
            GestureDetector(
              onTap: onTrailingTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  trailingActionLabel!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else if (trailingLabel != null)
            Text(
              trailingLabel!,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

class _ContinueReadingList extends StatelessWidget {
  const _ContinueReadingList({
    required this.items,
    required this.onItemTap,
  });

  final List<_ContinueReadingItem> items;
  final ValueChanged<_ContinueReadingItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 204,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 144,
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onItemTap(item),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ImagePlaceholder(
                      imagePath: item.comic.coverImage,
                      width: 144,
                      height: 138,
                      borderRadius: 0,
                      backgroundColor: const Color(0xFF1C1B1B),
                      borderColor: AppColors.border,
                      iconSize: 28,
                      iconColor: AppColors.textPrimary.withValues(alpha: 0.3),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item.comic.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.chapterLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 4,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Container(color: const Color(0xFF1C1B1B)),
                          FractionallySizedBox(
                            widthFactor: item.progress,
                            child: Container(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DailyUpdatesGrid extends StatelessWidget {
  const _DailyUpdatesGrid({
    required this.comics,
    required this.onComicTap,
  });

  final List<ComicModel> comics;
  final ValueChanged<ComicModel> onComicTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: comics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.56,
      ),
      itemBuilder: (context, index) {
        final comic = comics[index];
        final primaryGenre =
            comic.genres.isNotEmpty ? comic.genres.first : comic.status;
        final hasUpdateBadge =
            comic.releaseDay != null || comic.status == 'Ongoing';

        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onComicTap(comic),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ImagePlaceholder(
                        imagePath: comic.coverImage,
                        borderRadius: 0,
                        backgroundColor: const Color(0xFF1C1B1B),
                        borderColor: AppColors.border,
                        iconSize: 30,
                        iconColor: AppColors.textPrimary.withValues(alpha: 0.3),
                      ),
                      if (hasUpdateBadge)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'UP',
                              style: TextStyle(
                                color: AppColors.background,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: ValueListenableBuilder<Set<String>>(
                          valueListenable: DummyData.bookmarkedIds,
                          builder: (context, bookmarkedIds, _) {
                            final isBookmarked =
                                bookmarkedIds.contains(comic.id);
                            return Material(
                              color:
                                  AppColors.background.withValues(alpha: 0.78),
                              shape: CircleBorder(
                                side: BorderSide(
                                  color: isBookmarked
                                      ? AppColors.primary.withValues(alpha: 0.7)
                                      : AppColors.border,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () =>
                                    DummyData.toggleBookmark(comic.id),
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: Icon(
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 16,
                                    color: isBookmarked
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          comic.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                primaryGenre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  comic.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyCategoryCard extends StatelessWidget {
  const _EmptyCategoryCard({
    required this.category,
    required this.onReset,
  });

  final String category;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.auto_stories_outlined,
            size: 32,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            'No $category updates right now',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onReset,
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text('Show all genres'),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingItem {
  const _ContinueReadingItem({
    required this.comic,
    required this.chapterLabel,
    required this.progress,
  });

  final ComicModel comic;
  final String chapterLabel;
  final double progress;
}
