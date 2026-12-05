class Project {
  final String id;
  String name;
  String description;
  int colorValue;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.colorValue,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorValue': colorValue,
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Project',
        description: json['description'] as String? ?? '',
        colorValue: json['colorValue'] as int? ?? 0xFFFFFFFF,
      );
}
