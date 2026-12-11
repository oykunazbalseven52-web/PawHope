/// A session-only news update from a shelter team.
class ShelterPost {
  const ShelterPost({
    required this.id,
    required this.shelterId,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String shelterId;
  final String message;
  final DateTime createdAt;

  factory ShelterPost.fromJson(Map<String, dynamic> json) => ShelterPost(
    id: json['id'] as String,
    shelterId: json['shelterId'] as String,
    message: json['message'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'shelterId': shelterId,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };
}
