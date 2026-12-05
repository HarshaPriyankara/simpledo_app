class Note {
  final String id;
  String title;
  String body;
  int colorValue;
  final DateTime createdAt;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.colorValue,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'colorValue': colorValue,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        colorValue: json['colorValue'] as int? ?? 0xFFFFFFFF,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
