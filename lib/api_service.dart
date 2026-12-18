import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:rc_comic_app/models/comic_model.dart';
import 'package:rc_comic_app/models/comment_model.dart';
import 'package:rc_comic_app/models/episode_model.dart';

/// REST API contract layer for the RC Comic App.
///
/// Currently backed by [DummyData] for standalone frontend prototyping.
/// Backend integration team can swap each method body with HTTP calls
/// (e.g. Dio / http) and deserialize responses via `Model.fromJson(json)`.
class ApiService {
  const ApiService({this.baseUrl = 'https://api.rc-comics.example/v1'});

  final String baseUrl;

  /// GET /auth/login
  Future<bool> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return email.isNotEmpty && password.isNotEmpty;
  }

  /// GET /comics?genre=&search=
  Future<List<ComicModel>> fetchComics({String? genre, String? query}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return DummyData.comics;
  }

  /// GET /comics/{comicId}/episodes
  Future<List<EpisodeModel>> fetchEpisodes(String comicId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return DummyData.episodesForComic(comicId);
  }

  /// GET /episodes/{episodeId}/comments
  Future<List<CommentModel>> fetchComments(String episodeId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return DummyData.commentsForEpisode(episodeId);
  }

  /// POST /episodes/{episodeId}/comments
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

  /// POST /users/me/bookmarks/{comicId}
  Future<void> toggleBookmark(String comicId) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    DummyData.toggleBookmark(comicId);
  }

  /// POST /users/me/history
  Future<void> recordReadingProgress({
    required String comicId,
    required String episodeId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    DummyData.markEpisodeRead(comicId: comicId, episodeId: episodeId);
  }
}
