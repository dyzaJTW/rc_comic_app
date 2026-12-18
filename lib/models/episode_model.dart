/// Represents a single chapter or episode belonging to a comic series.
class EpisodeModel {
  const EpisodeModel({
    required this.id,
    required this.comicId,
    required this.episodeNumber,
    required this.title,
    required this.publishedAt,
    this.thumbnailUrl,
    this.panelImages = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLocked = false,
    this.isRead = false,
  });

  /// Creates an [EpisodeModel] from a REST API JSON map.
  factory EpisodeModel.fromJson(Map<String, dynamic> json) {
    final rawPublishedAt = json['published_at'] as String?;
    return EpisodeModel(
      id: json['id']?.toString() ?? '',
      comicId: json['comic_id']?.toString() ?? '',
      episodeNumber: (json['episode_number'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String?,
      panelImages: (json['panel_images'] as List<dynamic>?)
              ?.map((e) => e as String?)
              .toList() ??
          const [],
      publishedAt: rawPublishedAt != null
          ? DateTime.tryParse(rawPublishedAt) ?? DateTime.now()
          : DateTime.now(),
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      isLocked: json['is_locked'] as bool? ?? false,
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  final String id;
  final String comicId;
  final int episodeNumber;
  final String title;

  /// Local asset path or remote URL for the episode thumbnail.
  final String? thumbnailUrl;

  /// Ordered vertical strip image paths or URLs (nullable entries for placeholders).
  final List<String?> panelImages;

  final DateTime publishedAt;
  final int likeCount;
  final int commentCount;
  final bool isLocked;
  final bool isRead;

  /// Serializes this [EpisodeModel] into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'comic_id': comicId,
      'episode_number': episodeNumber,
      'title': title,
      'thumbnail_url': thumbnailUrl,
      'panel_images': panelImages,
      'published_at': publishedAt.toIso8601String(),
      'like_count': likeCount,
      'comment_count': commentCount,
      'is_locked': isLocked,
      'is_read': isRead,
    };
  }
}
