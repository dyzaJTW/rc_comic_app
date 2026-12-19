import 'package:flutter/foundation.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/models/comment_model.dart';
import 'package:rc_comic_app/models/episode_model.dart';

/// Placeholder datasets used until live REST API endpoints are connected.
///
/// All image path fields intentionally remain `null` or empty so local assets
/// or remote URLs can be dropped in seamlessly via [ImagePlaceholder].
abstract final class DummyData {
  static const String currentUserId = 'usr_current';
  static const String currentUsername = 'Diandra';

  /// Shared reactive authentication state (local state before Supabase Auth).
  static final ValueNotifier<bool> isLoggedIn = ValueNotifier<bool>(false);

  /// Shared reactive username for the active user session.
  static final ValueNotifier<String> currentUsernameNotifier =
      ValueNotifier<String>('Guest');

  /// Shared reactive email for the active user session.
  static final ValueNotifier<String> currentUserEmailNotifier =
      ValueNotifier<String>('');

  /// Menyimpan cache objek ComicModel dari API (mis. AniList) agar bisa tampil di Library.
  static final Map<String, ComicModel> _cachedComics = {};

  static final List<ComicModel> comics = [
    const ComicModel(
      id: 'comic_001',
      title: 'Neon Requiem',
      author: 'Kurogane Studio',
      synopsis: 'In a rain-slicked megacity run by neural syndicates, a rogue memory courier uncovers a black-market signal that can rewrite the dead.',
      genres: ['Cyberpunk', 'Action', 'Sci-Fi'],
      coverImage: null,
      bannerImage: null,
      rating: 4.9,
      viewCount: 2480000,
      subscriberCount: 412000,
      status: 'Ongoing',
      releaseDay: 'MON',
      isFeatured: true,
      episodeCount: 42,
    ),
    const ComicModel(
      id: 'comic_002',
      title: 'Ashes of the Eclipse',
      author: 'Sora Takahashi',
      synopsis: 'When the sun fractures during the centennial rite, an exiled blade-smith must forge seven cursed relics before winter swallows the realm.',
      genres: ['Dark Fantasy', 'Action'],
      coverImage: null,
      bannerImage: null,
      rating: 4.8,
      viewCount: 1850000,
      subscriberCount: 318000,
      status: 'Ongoing',
      releaseDay: 'WED',
      isFeatured: true,
      episodeCount: 68,
    ),
    const ComicModel(
      id: 'comic_003',
      title: 'Velvet Static',
      author: 'Mina Park',
      synopsis: 'Two rival late-night pirate radio hosts accidentally broadcast on the same encrypted frequency—and start falling for the voice across the static.',
      genres: ['Romance', 'Drama'],
      coverImage: null,
      bannerImage: null,
      rating: 4.7,
      viewCount: 970000,
      subscriberCount: 194000,
      status: 'Ongoing',
      releaseDay: 'FRI',
      isFeatured: false,
      episodeCount: 29,
    ),
    const ComicModel(
      id: 'comic_004',
      title: 'Zero-G Courier',
      author: 'Astra Collective',
      synopsis: 'Hauling contraband through derelict orbital rings pays well—until a routine cargo pod wakes up and calls the pilot by name.',
      genres: ['Sci-Fi', 'Thriller'],
      coverImage: null,
      bannerImage: null,
      rating: 4.6,
      viewCount: 640000,
      subscriberCount: 121000,
      status: 'Ongoing',
      releaseDay: 'SAT',
      isFeatured: false,
      episodeCount: 18,
    ),
    const ComicModel(
      id: 'comic_005',
      title: 'Crimson Alley: Case 09',
      author: 'D. H. Kwon',
      synopsis: 'A sleep-deprived forensic illustrator realizes every crime scene she sketches begins predicting the next victim 24 hours ahead.',
      genres: ['Mystery', 'Thriller'],
      coverImage: null,
      bannerImage: null,
      rating: 4.9,
      viewCount: 3120000,
      subscriberCount: 530000,
      status: 'Completed',
      releaseDay: null,
      isFeatured: true,
      episodeCount: 95,
    ),
  ];

  static final List<EpisodeModel> episodes = [
    EpisodeModel(
      id: 'ep_001_01',
      comicId: 'comic_001',
      episodeNumber: 1,
      title: 'Sector 9 Rain',
      thumbnailUrl: null,
      panelImages: const [null, null, null, null],
      publishedAt: DateTime(2026, 10, 5),
      likeCount: 18420,
      commentCount: 642,
      isRead: true,
    ),
    EpisodeModel(
      id: 'ep_001_02',
      comicId: 'comic_001',
      episodeNumber: 2,
      title: 'Dead Frequency',
      thumbnailUrl: null,
      panelImages: const [null, null, null, null],
      publishedAt: DateTime(2026, 10, 12),
      likeCount: 16210,
      commentCount: 518,
      isRead: true,
    ),
    EpisodeModel(
      id: 'ep_001_03',
      comicId: 'comic_001',
      episodeNumber: 3,
      title: 'Ghost in the Glass',
      thumbnailUrl: null,
      panelImages: const [null, null, null, null],
      publishedAt: DateTime(2026, 10, 19),
      likeCount: 15940,
      commentCount: 489,
      isRead: false,
    ),
    EpisodeModel(
      id: 'ep_001_04',
      comicId: 'comic_001',
      episodeNumber: 4,
      title: 'Chrome Heartbeat',
      thumbnailUrl: null,
      panelImages: const [null, null, null, null],
      publishedAt: DateTime(2026, 10, 26),
      likeCount: 14120,
      commentCount: 410,
      isLocked: true,
    ),
    EpisodeModel(
      id: 'ep_002_01',
      comicId: 'comic_002',
      episodeNumber: 1,
      title: 'The Fractured Dawn',
      thumbnailUrl: null,
      panelImages: const [null, null, null],
      publishedAt: DateTime(2026, 9, 14),
      likeCount: 12350,
      commentCount: 390,
      isRead: false,
    ),
    EpisodeModel(
      id: 'ep_002_02',
      comicId: 'comic_002',
      episodeNumber: 2,
      title: 'Ember Forge',
      thumbnailUrl: null,
      panelImages: const [null, null, null],
      publishedAt: DateTime(2026, 9, 21),
      likeCount: 11890,
      commentCount: 312,
      isRead: false,
    ),
    EpisodeModel(
      id: 'ep_003_01',
      comicId: 'comic_003',
      episodeNumber: 1,
      title: 'Midnight Bandwidth',
      thumbnailUrl: null,
      panelImages: const [null, null, null],
      publishedAt: DateTime(2026, 11, 1),
      likeCount: 8430,
      commentCount: 274,
      isRead: false,
    ),
    EpisodeModel(
      id: 'ep_004_01',
      comicId: 'comic_004',
      episodeNumber: 1,
      title: 'Docking Bay 7',
      thumbnailUrl: null,
      panelImages: const [null, null, null],
      publishedAt: DateTime(2026, 11, 8),
      likeCount: 6120,
      commentCount: 195,
      isRead: false,
    ),
    EpisodeModel(
      id: 'ep_005_01',
      comicId: 'comic_005',
      episodeNumber: 1,
      title: 'Charcoal Prophecy',
      thumbnailUrl: null,
      panelImages: const [null, null, null, null],
      publishedAt: DateTime(2026, 8, 12),
      likeCount: 21400,
      commentCount: 830,
      isRead: false,
    ),
  ];

  static final List<CommentModel> comments = [
    CommentModel(
      id: 'cmt_001',
      comicId: 'comic_001',
      episodeId: 'ep_001_01',
      userId: 'usr_101',
      username: 'PixelDrifter',
      userAvatar: null,
      content: 'The neon lighting against the pure black gutters hits so hard. Instant subscribe.',
      createdAt: DateTime(2026, 10, 5, 21, 15),
      likeCount: 1420,
      replyCount: 24,
      isTopComment: true,
    ),
    CommentModel(
      id: 'cmt_002',
      comicId: 'comic_001',
      episodeId: 'ep_001_01',
      userId: 'usr_102',
      username: 'KitsuneInk',
      userAvatar: null,
      content: 'Did anyone catch the frequency number on the billboard in panel 3? Definitely foreshadowing.',
      createdAt: DateTime(2026, 10, 6, 9, 40),
      likeCount: 685,
      replyCount: 11,
      isTopComment: true,
    ),
    CommentModel(
      id: 'cmt_003',
      comicId: 'comic_001',
      episodeId: 'ep_001_03',
      userId: 'usr_103',
      username: 'MidnightReader',
      userAvatar: null,
      content: 'Wait—the courier actually knew the target before the memory wipe?! That cliffhanger is brutal.',
      createdAt: DateTime(2026, 10, 19, 23, 5),
      likeCount: 412,
      replyCount: 7,
      isSpoiler: true,
    ),
    CommentModel(
      id: 'cmt_004',
      comicId: 'comic_002',
      episodeId: 'ep_002_01',
      userId: 'usr_104',
      username: 'AshBlade99',
      userAvatar: null,
      content: 'Sora Takahashi never misses with worldbuilding. The eclipse panel gave me chills.',
      createdAt: DateTime(2026, 9, 14, 18, 22),
      likeCount: 530,
      replyCount: 5,
      isTopComment: true,
    ),
  ];

  /// Shared reactive set of bookmarked comic IDs synced across screens (mulai kosong).
  static final ValueNotifier<Set<String>> bookmarkedIds =
      ValueNotifier<Set<String>>({});

  /// Shared reactive reading history: ordered list of comic IDs (most recent first).
  static final ValueNotifier<List<String>> readComicIds =
      ValueNotifier<List<String>>([]);

  /// Maps comicId -> last read episodeId.
  static final Map<String, String> lastReadEpisodeByComic = {};

  /// Shared reactive list of comments posted by the current user.
  static final ValueNotifier<List<CommentModel>> userComments =
      ValueNotifier<List<CommentModel>>([]);

  /// Simpan objek ComicModel ke cache agar bisa ditampilkan di Library.
  static void cacheComic(ComicModel comic) {
    _cachedComics[comic.id] = comic;
  }

  /// Cari ComicModel berdasarkan ID dari cache API maupun daftar dummy.
  static ComicModel? getComicById(String comicId) {
    final cached = _cachedComics[comicId];
    if (cached != null) return cached;
    for (final dummy in comics) {
      if (dummy.id == comicId) return dummy;
    }
    return null;
  }

  /// Simpan sesi login lokal dari input email atau username.
  static void loginUser({required String identifier}) {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty) return;

    final isEmail = trimmed.contains('@');
    final username = isEmail ? trimmed.split('@').first.trim() : trimmed;
    currentUsernameNotifier.value = username.isNotEmpty
        ? username
        : currentUsername;
    currentUserEmailNotifier.value = isEmail
        ? trimmed
        : '${username.toLowerCase()}@rc-comic.app';
    isLoggedIn.value = true;
  }

  /// Reset sesi login lokal ke status guest / belum login.
  static void logoutUser() {
    isLoggedIn.value = false;
    currentUsernameNotifier.value = 'Guest';
    currentUserEmailNotifier.value = '';
  }

  /// Ambil daftar ComicModel yang sedang di-bookmark (prioritas dari cache API, fallback ke DummyData.comics).
  static List<ComicModel> getBookmarkedComics() {
    final result = <ComicModel>[];
    for (final id in bookmarkedIds.value) {
      final cached = _cachedComics[id];
      if (cached != null) {
        result.add(cached);
        continue;
      }
      for (final dummy in comics) {
        if (dummy.id == id) {
          result.add(dummy);
          break;
        }
      }
    }
    return result;
  }

  /// Ambil daftar ComicModel dari riwayat baca (prioritas dari cache API, fallback ke DummyData.comics).
  static List<ComicModel> getReadComics() {
    final result = <ComicModel>[];
    for (final id in readComicIds.value) {
      final comic = getComicById(id);
      if (comic != null) {
        result.add(comic);
      }
    }
    return result;
  }

  /// Returns `true` if [comicId] is currently bookmarked.
  static bool isBookmarked(String comicId) {
    return bookmarkedIds.value.contains(comicId);
  }

  /// Toggles bookmark membership for [comicId] and notifies all listeners.
  static void toggleBookmark(String comicId) {
    final next = Set<String>.from(bookmarkedIds.value);
    if (!next.add(comicId)) {
      next.remove(comicId);
    }
    bookmarkedIds.value = next;
  }

  /// Adds [comicId] to bookmarks if not already present.
  static void addBookmark(String comicId) {
    if (bookmarkedIds.value.contains(comicId)) return;
    bookmarkedIds.value = {...bookmarkedIds.value, comicId};
  }

  /// Removes [comicId] from bookmarks if present.
  static void removeBookmark(String comicId) {
    if (!bookmarkedIds.value.contains(comicId)) return;
    final next = Set<String>.from(bookmarkedIds.value)..remove(comicId);
    bookmarkedIds.value = next;
  }

  /// Records that the user read [episodeId] of [comicId], updating history & Profile stats.
  static void markEpisodeRead({
    required String comicId,
    required String episodeId,
  }) {
    lastReadEpisodeByComic[comicId] = episodeId;
    final updatedHistory = [
      comicId,
      ...readComicIds.value.where((id) => id != comicId),
    ];
    readComicIds.value = updatedHistory;
  }

  /// Adds a new comment by the current user and updates both episode & Profile lists.
  static CommentModel addUserComment({
    required String comicId,
    required String episodeId,
    required String content,
    bool isSpoiler = false,
  }) {
    final activeUsername =
        isLoggedIn.value && currentUsernameNotifier.value.trim().isNotEmpty
        ? currentUsernameNotifier.value
        : currentUsername;

    final newComment = CommentModel(
      id: 'cmt_${DateTime.now().millisecondsSinceEpoch}',
      comicId: comicId,
      episodeId: episodeId,
      userId: currentUserId,
      username: activeUsername,
      userAvatar: null,
      content: content.trim(),
      createdAt: DateTime.now(),
      likeCount: 1,
      replyCount: 0,
      isTopComment: false,
      isSpoiler: isSpoiler,
    );
    comments.insert(0, newComment);
    userComments.value = [newComment, ...userComments.value];
    return newComment;
  }

  /// Returns episodes belonging to [comicId], sorted by episode number ascending.
  static List<EpisodeModel> episodesForComic(String comicId) {
    return episodes.where((episode) => episode.comicId == comicId).toList()
      ..sort((a, b) => a.episodeNumber.compareTo(b.episodeNumber));
  }

  /// Returns comments for [episodeId], prioritizing top comments first.
  static List<CommentModel> commentsForEpisode(String episodeId) {
    return comments.where((comment) => comment.episodeId == episodeId).toList()
      ..sort((a, b) {
        if (a.isTopComment != b.isTopComment) {
          return a.isTopComment ? -1 : 1;
        }
        return b.likeCount.compareTo(a.likeCount);
      });
  }
}
