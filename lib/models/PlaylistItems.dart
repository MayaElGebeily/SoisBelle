class playlistItems{
  String id;
  DateTime publishedAt;
  String channelId;
  String title;
  String description;
  String thumbnailUrl;
  String channelTitle;
  String videoOwnerChannelTitle;
  String videoOwnerChannelId;
  String playlistId;

  playlistItems({
    required this.id,
    required this.publishedAt,
    required this.channelId,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.channelTitle,
    required this.videoOwnerChannelTitle,
    required this.videoOwnerChannelId,
    required this.playlistId,
});
  factory playlistItems.fromJson(Map<String, dynamic> json) {
    return playlistItems(
      id: json['id'],
      publishedAt: json['snippet']['publishedAt'],
      channelId: json['snippet']['channelId'],
      title: json['snippet']['title'],
      description: json['snippet']['description'],
      thumbnailUrl: json['snippet']['thumbnails']['url'],
      channelTitle: json['channelTitle'],
      videoOwnerChannelTitle: json['videoOwnerChannelTitle'],
      videoOwnerChannelId: json['videoOwnerChannelId'],
      playlistId: json['playlistId'],
    );
  }
}