import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/models/comment_model.dart';
import 'package:rc_comic_app/models/episode_model.dart';

/// REST/GraphQL API service for RC Comic App using the official AniList API.
class ApiService {
  const ApiService({this.baseUrl = 'https://graphql.anilist.co'});

  final String baseUrl;

  String _cleanDescription(dynamic raw) {
    final text = (raw ?? '').toString().trim();
    if (text.isEmpty) {
      return 'Ketuk untuk melihat detail dan daftar chapter.';
    }
    return text
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&#039;', "'")
        .trim();
  }

  String _formatStatus(dynamic rawStatus) {
    switch ((rawStatus ?? '').toString().toUpperCase()) {
      case 'RELEASING':
        return 'Ongoing';
      case 'FINISHED':
        return 'Completed';
      case 'HIATUS':
        return 'Hiatus';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return 'Ongoing';
    }
  }

  Future<bool> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return email.isNotEmpty && password.isNotEmpty;
  }

  /// Mengambil daftar komik aman (isAdult: false) dari AniList GraphQL API
  Future<List<ComicModel>> fetchComics({String? genre, String? query}) async {
    const gqlQuery = '''
      query (\$page: Int, \$perPage: Int, \$search: String, \$genre_in: [String]) {
        Page(page: \$page, perPage: \$perPage) {
          media(
            type: MANGA,
            isAdult: false,
            sort: POPULARITY_DESC,
            search: \$search,
            genre_in: \$genre_in
          ) {
            id
            title {
              english
              romaji
              native
            }
            description(asHtml: false)
            genres
            coverImage {
              extraLarge
              large
            }
            bannerImage
            averageScore
            popularity
            favourites
            status
            chapters
          }
        }
      }
    ''';

    final Map<String, dynamic> variables = {'page': 1, 'perPage': 20};

    if (query != null && query.trim().isNotEmpty) {
      variables['search'] = query.trim();
    }

    final normalizedGenre = genre?.trim();
    if (normalizedGenre != null &&
        normalizedGenre.isNotEmpty &&
        normalizedGenre.toLowerCase() != 'all') {
      variables['genre_in'] = [normalizedGenre];
    }

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'query': gqlQuery, 'variables': variables}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil daftar komik (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final pageData = decoded['data']?['Page'] as Map<String, dynamic>?;
    final items = (pageData?['media'] as List<dynamic>?) ?? const [];

    final comics = [];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;

      final titleObj = (item['title'] as Map<String, dynamic>?) ?? const {};
      final title =
          (titleObj['english'] ??
                  titleObj['romaji'] ??
                  titleObj['native'] ??
                  'Untitled')
              .toString()
              .trim();

      final coverObj =
          (item['coverImage'] as Map<String, dynamic>?) ?? const {};
      final coverUrl = (coverObj['extraLarge'] ?? coverObj['large'])
          ?.toString();
      final bannerUrl = (item['bannerImage'] ?? coverUrl)?.toString();

      final rawGenres = (item['genres'] as List<dynamic>?) ?? const [];
      final genres = rawGenres.map((g) => g.toString()).toList();

      final scoreNum = (item['averageScore'] as num?)?.toDouble();
      final rating = scoreNum != null ? (scoreNum / 20.0) : 4.5;

      comics.add(
        ComicModel.fromJson({
          'id': (item['id'] ?? '').toString(),
          'title': title.isNotEmpty ? title : 'Untitled',
          'author': 'AniList',
          'synopsis': _cleanDescription(item['description']),
          'genres': genres.isNotEmpty ? genres : const ['Manga'],
          'cover_image': coverUrl,
          'banner_image': bannerUrl,
          'rating': double.parse(rating.toStringAsFixed(1)),
          'view_count': (item['popularity'] as num?)?.toInt() ?? 0,
          'subscriber_count': (item['favourites'] as num?)?.toInt() ?? 0,
          'status': _formatStatus(item['status']),
          'release_day': 'Weekly',
          'is_featured': false,
          'episode_count': (item['chapters'] as num?)?.toInt() ?? 0,
        }),
      );
    }

    return comics.cast<ComicModel>();
  }

  /// Sementara pakai data dummy karena AniList hanya menyediakan metadata/katalog.
  Future<List<EpisodeModel>> fetchEpisodes(String comicId) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return DummyData.episodesForComic(comicId);
  }

  /// Sementara dikosongkan karena AniList tidak menyediakan gambar halaman chapter.
  Future<List<String>> fetchChapterPanels(String episodeId) async {
    return const [];
  }

  Future<List<CommentModel>> fetchComments(String episodeId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return DummyData.commentsForEpisode(episodeId);
  }

  Future<CommentModel> postComment({
    required String comicId,
    required String episodeId,
    required String content,
    bool isSpoiler = false,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return DummyData.addUserComment(
      comicId: comicId,
      episodeId: episodeId,
      content: content,
      isSpoiler: isSpoiler,
    );
  }

  Future<void> toggleBookmark(String comicId) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    DummyData.toggleBookmark(comicId);
  }

  Future<void> recordReadingProgress({
    required String comicId,
    required String episodeId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    DummyData.markEpisodeRead(comicId: comicId, episodeId: episodeId);
  }

  static const String _comicVineApiKey =
      'bbaebee2dbd8ea6660146dc0b1d5f83206651d04';

  /// Ambil daftar komik Marvel dari ComicVine API dan map ke ComicModel.
  Future<List<ComicModel>> fetchMarvelComics({String query = 'Marvel'}) async {
    final rawUrl =
        'https://comicvine.gamespot.com/api/search/'
        '?api_key=$_comicVineApiKey'
        '&format=json'
        '&resources=volume'
        '&query=${Uri.encodeComponent(query)}'
        '&limit=20';

    // Menggunakan CORS proxy ringan agar tidak diblokir browser di Flutter Web
    // Ganti corsproxy.io dengan allorigins.win
    final proxyUrl =
        'https://bchivyhuskcivtkabqkl.supabase.co/functions/v1/comicvine-proxy?query=${Uri.encodeComponent(query)}';
    final response = await http.get(Uri.parse(proxyUrl));
    if (response.statusCode != 200) {
      throw Exception('ComicVine error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>?) ?? [];

    return results.map((item) {
      final map = item as Map<String, dynamic>;
      final id = map['id']?.toString() ?? '';
      final imageMap = map['image'] as Map<String, dynamic>?;
      final publisherMap = map['publisher'] as Map<String, dynamic>?;

      // 1. Bagian deskripsi (tetap sama, jangan dihapus)
      final rawDesc =
          map['deck']?.toString() ??
          map['description']?.toString() ??
          'No synopsis available.';
      final cleanSynopsis = rawDesc.replaceAll(RegExp(r'<[^>]*>'), '').trim();

      // 2. TAMBAHKAN INI (tepat di bawah cleanSynopsis)
      final rawCover = imageMap?['medium_url']?.toString();
      final rawBanner = imageMap?['original_url']?.toString();

      const fnBase =
          'https://bchivyhuskcivtkabqkl.supabase.co/functions/v1/comicvine-proxy';
      final coverUrl = (rawCover != null && rawCover.isNotEmpty)
          ? '$fnBase?img=${Uri.encodeComponent(rawCover)}'
          : null;
      final bannerUrl = (rawBanner != null && rawBanner.isNotEmpty)
          ? '$fnBase?img=${Uri.encodeComponent(rawBanner)}'
          : null;

      return ComicModel(
        id: 'cv_$id',
        title: map['name']?.toString() ?? 'Untitled Comic',
        author: publisherMap?['name']?.toString() ?? 'Marvel Comics',
        synopsis: cleanSynopsis.isNotEmpty
            ? cleanSynopsis
            : 'No synopsis available.',
        genres: const ['Superhero', 'Action'],
        // 3. UBAH dua baris ini pakai variabel yang baru dibuat
        coverImage: coverUrl,
        bannerImage: bannerUrl,
        rating: 4.5,
        viewCount: 0,
        subscriberCount: 0,
        status: 'Ongoing',
        releaseDay: null,
        isFeatured: false,
        episodeCount: (map['count_of_issues'] as num?)?.toInt() ?? 0,
      );
    }).toList();
  }

  /// Menggabungkan komik AniList dan Marvel (ComicVine) menjadi satu list.
  /// Menggabungkan komik AniList dan Marvel (ComicVine) menjadi satu list.
  Future<List<ComicModel>> fetchAllComics({
    String? genre,
    String? query,
  }) async {
    final searchQuery = (query != null && query.trim().isNotEmpty)
        ? query.trim()
        : null;

    final results = await Future.wait([
      fetchComics(genre: genre, query: searchQuery),
      fetchMarvelComics(query: searchQuery ?? 'Marvel').catchError((e) {
        debugPrint('ERROR COMICVINE: $e');
        return <ComicModel>[];
      }),
    ]);

    final aniListComics = results[0];
    final marvelComics = results[1];
    debugPrint(
      'LOADED: ${aniListComics.length} AniList + ${marvelComics.length} Marvel',
    );

    final combined = <ComicModel>[...aniListComics, ...marvelComics];

    for (final comic in combined) {
      DummyData.cacheComic(comic);
    }

    return combined;
  }
}
