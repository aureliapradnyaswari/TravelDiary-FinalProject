const categories = ['Nature', 'Culture', 'Food', 'City', 'Adventure', 'Other'];

class Diary {
  final int? id;
  final String title, destination, category, description;
  final DateTime start, end;
  final int rating;
  final String? imagePath;
  const Diary({
    this.id,
    required this.title,
    required this.destination,
    required this.category,
    required this.description,
    required this.start,
    required this.end,
    required this.rating,
    this.imagePath,
  });
  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'destination': destination,
    'category': category,
    'description': description,
    'start_date': start.toIso8601String(),
    'end_date': end.toIso8601String(),
    'rating': rating,
    'image_path': imagePath,
  };
  factory Diary.fromMap(Map<String, Object?> m) => Diary(
    id: m['id'] as int?,
    title: m['title'] as String,
    destination: m['destination'] as String,
    category: m['category'] as String,
    description: m['description'] as String,
    start: DateTime.parse(m['start_date'] as String),
    end: DateTime.parse(m['end_date'] as String),
    rating: m['rating'] as int,
    imagePath: m['image_path'] as String?,
  );
}
