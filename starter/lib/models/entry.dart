// A single memory card entry.
// This is the core data model of the whole app — every screen uses this class.
class Entry {
  final String id;
  final String title;
  final String text;
  final DateTime date;
  final List<String> tags;
  final List<String> imagePaths;
  final String? location;

  const Entry({
    required this.id,
    required this.title,
    required this.text,
    required this.date,
    this.tags = const [],
    this.imagePaths = const [],
    this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'text': text,
      'date': date.toIso8601String(),
      'tags': tags,
      'imagePaths': imagePaths,
      'location': location,
    };
  }

  factory Entry.fromJson(Map<String, dynamic> json) {
    final paths = List<String>.from(json['imagePaths'] as List? ?? []);
    final oldPath = json['imagePath'] as String?;
    if (paths.isEmpty && oldPath != null) {
      paths.add(oldPath);
    }

    return Entry(
      id: json['id'] as String,
      title: json['title'] as String,
      text: json['text'] as String,
      date: DateTime.parse(json['date'] as String),
      tags: List<String>.from(json['tags'] as List? ?? []),
      imagePaths: paths,
      location: json['location'] as String?,
    );
  }

  Entry copyWith({
    String? id,
    String? title,
    String? text,
    DateTime? date,
    List<String>? tags,
    List<String>? imagePaths,
    String? location,
  }) {
    return Entry(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      date: date ?? this.date,
      tags: tags ?? this.tags,
      imagePaths: imagePaths ?? this.imagePaths,
      location: location ?? this.location,
    );
  }
}