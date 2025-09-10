class Comments{
  String id;
  String authorDisplayName;
  String authorProfileImageUrl;
  int likeCount;
  DateTime publishedAt;

  Comments({
    required this.id,
    required this.authorDisplayName,
    required this.authorProfileImageUrl,
    required this.likeCount,
    required this.publishedAt,
  });
  factory Comments.fromJson(Map<String, dynamic> json) {
    return Comments(
      id: json['id'],
      authorDisplayName: json['snippet']['authorDisplayName'],
      authorProfileImageUrl: json['snippet']['authorProfileImageUrl'],
      likeCount: json['likeCount'],
      publishedAt: json['publishedAt'],
    );
  }
}