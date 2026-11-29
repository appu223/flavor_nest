class YoutubeVideo {
  const YoutubeVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.channelTitle,
  });

  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String channelTitle;

  factory YoutubeVideo.fromJson(Map<String, dynamic> json) {
    final snippet = json['snippet'] as Map<String, dynamic>? ?? {};
    final idMap = json['id'] as Map<String, dynamic>? ?? {};
    final videoId = (idMap['videoId'] ?? '').toString();

    final thumbnails = snippet['thumbnails'] as Map<String, dynamic>? ?? {};
    final highThumb = thumbnails['high'] as Map<String, dynamic>? ?? {};
    final mediumThumb = thumbnails['medium'] as Map<String, dynamic>? ?? {};
    final defaultThumb = thumbnails['default'] as Map<String, dynamic>? ?? {};

    final thumbUrl = (highThumb['url'] ??
            mediumThumb['url'] ??
            defaultThumb['url'] ??
            '')
        .toString();

    return YoutubeVideo(
      id: videoId,
      title: (snippet['title'] ?? 'Untitled Video').toString(),
      description: (snippet['description'] ?? '').toString(),
      thumbnailUrl: thumbUrl,
      channelTitle: (snippet['channelTitle'] ?? '').toString(),
    );
  }
}
