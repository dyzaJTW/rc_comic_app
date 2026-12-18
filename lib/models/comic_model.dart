/// Represents a Webtoon or comic series in the RC catalog.
class ComicModel {
  const ComicModel({
    required this.id,
    required this.title,
    required this.author,
    required this.synopsis,
    required this.genres,
    this.coverImage,
    this.bannerImage,
    this.rating = 0.0,
    this.viewCount = 0,
    this.subscriberCount = 0,
    this.status = 'Ongoing',
    this.releaseDay,
    this.isFeatured = false,
    this.episodeCount = 0,
  });

  /// Creates a [ComicModel] from a REST API JSON map.
  factory ComicModel.fromJson(Map<String, dynamic> json) {
    return ComicModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? 'Unknown Creator',
      synopsis: json['synopsis'] as String? ?? '',
      genres: (json['genres'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      coverImage: json['cover_image'] as String?,
      bannerImage: json['banner_image'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      subscriberCount: (json['subscriber_count'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'Ongoing',
      releaseDay: json['release_day'] as String?,
      isFeatured: json['is_featured'] as bool? ?? false,
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String title;
  final String author;
  final String synopsis;
  final List<String> genres;

  /// Local asset path or remote image URL for the vertical cover thumbnail.
  final String? coverImage;

  /// Local asset path or remote image URL for the wide hero banner.
  final String? bannerImage;

  final double rating;
  final int viewCount;
  final int subscriberCount;
  final String status;
  final String? releaseDay;
  final bool isFeatured;
  final int episodeCount;

  /// Serializes this [ComicModel] into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'synopsis': synopsis,
      'genres': genres,
      'cover_image': coverImage,
      'banner_image': bannerImage,
      'rating': rating,
      'view_count': viewCount,
      'subscriber_count': subscriberCount,
      'status': status,
      'release_day': releaseDay,
      'is_featured': isFeatured,
      'episode_count': episodeCount,
    };
  }
}
