class VideoItem{
  final String id;
  final String title;
  final String description;
  final String url;
  final String channelTitle;
  final DateTime publishedAt;
  String? localPath;

  VideoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.channelTitle,
    required this.publishedAt,
    this.localPath,
  });
  factory VideoItem.fromJson(Map<String, dynamic> json) {
    return VideoItem(
      id: json['id'],
      title: json['snippet']['title'],
      description: json['snippet']['description'],
      url: json['snippet']['thumbnails']['high']['url'],
      channelTitle: json['snippet']['channelTitle'],
      publishedAt: DateTime.parse(json['snippet']['publishedAt'],),);
  }
}