import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rc_comic_app/api_service.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';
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

  final ApiService _apiService = const ApiService();
  late final PageController _heroController;

  List<ComicModel> _allComics = [];
  List<ComicModel> _featuredComics = [];
  List<_ContinueReadingItem> _continueReadingItems = [];

  bool _isLoading = true;
  bool _isCategoryLoading = false;
  String? _errorMessage;
  int _currentHeroIndex = 0;
  String _selectedCategory = 'All';
  int _categoryRequestId = 0;

  @override
  void initState() {
    super.initState();
    _heroController = PageController();
    _loadComics();
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  Future<void> _loadComics() async {
    final requestId = ++_categoryRequestId;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final comics = await _apiService.fetchComics(
        genre: _selectedCategory == 'All' ? null : _selectedCategory,
      );
      if (!mounted || requestId != _categoryRequestId) return;

      setState(() {
        _allComics = comics;
        if (_selectedCategory == 'All' || _featuredComics.isEmpty) {
          // Ambil 5 komik pertama untuk hero carousel (karena AniList tidak punya flag isFeatured)
          _featuredComics = comics.take(5).toList();
          _continueReadingItems = comics
              .take(6)
              .map(
                (comic) => _ContinueReadingItem(
                  comic: comic,
                  chapterLabel: 'Ch. 1',
                  progress: 0.25,
                ),
              )
              .toList();
        }
        _isLoading = false;
        _isCategoryLoading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _categoryRequestId) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isCategoryLoading = false;
      });
    }
  }

  Future<void> _selectCategory(String category) async {
    if (category == _selectedCategory) return;
    final requestId = ++_categoryRequestId;
    setState(() {
      _selectedCategory = category;
      _isCategoryLoading = true;
    });

    try {
      final comics = await _apiService.fetchComics(
        genre: category == 'All' ? null : category,
      );
      if (!mounted || requestId != _categoryRequestId) return;
      setState(() {
        _allComics = comics;
        _isCategoryLoading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _categoryRequestId) return;
      setState(() {
        _allComics = [];
        _isCategoryLoading = false;
      });
    }
  }

  List<ComicModel> get _filteredComics {
    if (_selectedCategory == 'All') {
      return _allComics;
    }
    final query = _selectedCategory.trim().toLowerCase();
    return _allComics
        .where(
          (comic) => comic.genres.any(
            (genre) => genre.trim().toLowerCase() == query,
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
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _errorMessage != null
              ? _ErrorStateCard(
                  message: _errorMessage!,
                  onRetry: _loadComics,
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: _loadComics,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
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
                          onSelected: _selectCategory,
                        ),
                        if (_continueReadingItems.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: 'Continue Reading',
                            trailingActionLabel: 'See all',
                            onTrailingTap: () {
                              _showPlaceholderFeedback(
                                  'Reading history coming soon');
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
                          child: _isCategoryLoading
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 32),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                )
                              : filteredComics.isEmpty
                                  ? _EmptyCategoryCard(
                                      category: _selectedCategory,
                                      onReset: () => _selectCategory('All'),
                                    )
                                  : _DailyUpdatesGrid(
                                      comics: filteredComics,
                                      onComicTap: _openComicDetail,
                                    ),
                        ),
                      ],
                    ),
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

class _ErrorStateCard extends StatelessWidget {
  const _ErrorStateCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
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
                'Gagal memuat komik',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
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
                onPressed: onRetry,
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
                              color:
                                  AppColors.textPrimary.withValues(alpha: 0.9),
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
            color: isSelected ? AppColors.primary : AppColors.surface,
            shape: StadiumBorder(
              side: isSelected
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.border, width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelected(category),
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
                      fontSize: 12.5,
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
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          if (trailingActionLabel != null && onTrailingTap != null)
            GestureDetector(
              onTap: onTrailingTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  trailingActionLabel!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else if (trailingLabel != null)
            Text(
              trailingLabel!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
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
      height: 198,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: 112,
            child: Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border, width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onItemTap(item),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ImagePlaceholder(
                      imagePath: item.comic.coverImage,
                      height: 132,
                      width: double.infinity,
                      borderRadius: 0,
                      backgroundColor: const Color(0xFF1C1B1B),
                      borderColor: AppColors.border,
                      iconSize: 26,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.comic.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              item.chapterLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: item.progress.clamp(0.0, 1.0),
                                minHeight: 4,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 560 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: comics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.54,
          ),
          itemBuilder: (context, index) {
            final comic = comics[index];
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
                            iconColor: AppColors.textPrimary.withValues(
                              alpha: 0.3,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                primaryGenre,
                                style: const TextStyle(
                                  color: AppColors.background,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comic.title,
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
                                  comic.author,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  comic.status,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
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
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.auto_stories_outlined,
            size: 34,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          const Text(
            'Tidak ada komik untuk genre ini',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Belum ada komik dengan genre $category saat ini.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onReset,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: const StadiumBorder(),
            ),
            child: const Text('Show All'),
          ),
        ],
      ),
    );
  }
}