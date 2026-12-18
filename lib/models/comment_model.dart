/// Represents a reader comment on a comic series or episode.
class CommentModel {
  const CommentModel({
    required this.id,
    required this.comicId,
    required this.userId,
    required this.username,
    required this.content,
    required this.createdAt,
    this.episodeId,
    this.userAvatar,
    this.likeCount = 0,
    this.replyCount = 0,
    this.isSpoiler = false,
    this.isTopComment = false,
  });

  /// Creates a [CommentModel] from a REST API JSON map.
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'] as String?;
    return CommentModel(
      id: json['id']?.toString() ?? '',
      comicId: json['comic_id']?.toString() ?? '',
      episodeId: json['episode_id']?.toString(),
      userId: json['user_id']?.toString() ?? '',
      username: json['username'] as String? ?? 'Anonymous',
      userAvatar: json['user_avatar'] as String?,
      content: json['content'] as String? ?? '',
      createdAt: rawCreatedAt != null
          ? DateTime.tryParse(rawCreatedAt) ?? DateTime.now()
          : DateTime.now(),
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      replyCount: (json['reply_count'] as num?)?.toInt() ?? 0,
      isSpoiler: json['is_spoiler'] as bool? ?? false,
      isTopComment: json['is_top_comment'] as bool? ?? false,
    );
  }

  final String id;
  final String comicId;
  final String? episodeId;
  final String userId;
  final String username;

  /// Local asset path or remote URL for the commenter's avatar.
  final String? userAvatar;

  final String content;
  final DateTime createdAt;
  final int likeCount;
  final int replyCount;
  final bool isSpoiler;
  final bool isTopComment;

  /// Serializes this [CommentModel] into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'comic_id': comicId,
      'episode_id': episodeId,
      'user_id': userId,
      'username': username,
      'user_avatar': userAvatar,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'like_count': likeCount,
      'reply_count': replyCount,
      'is_spoiler': isSpoiler,
      'is_top_comment': isTopComment,
    };
  }
}
