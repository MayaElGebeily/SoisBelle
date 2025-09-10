class Categories{
  String id;
  String channelId;
  String title;

  Categories({
    required this.id,
    required this.channelId,
    required this.title,
  });
  factory Categories.fromJson(Map<String, dynamic> json) {
    return Categories(
      id: json['id'],
      channelId: json['snippet']['channelId'],
      title: json['snippet']['title'],
    );
  }
}