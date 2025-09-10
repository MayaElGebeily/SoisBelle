class Captions{
  String id;
  String language;
  String videoId;
  String name;

  Captions({
    required this.id,
    required this.language,
    required this.videoId,
    required this.name,
  });

  factory Captions.fromJson(Map<String, dynamic> json) {
    return Captions(
      id: json['id'],
      language: json['snippet']['language'],
      videoId: json['snippet']['videoId'],
      name: json['snippet']['name'],
    );
  }

}