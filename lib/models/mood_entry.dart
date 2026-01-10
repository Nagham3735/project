class MoodEntry {
  final String id;
  final String mood;
  final String note;
  final DateTime date;
  final String icon;
  final String? imageUrl; // <--- هذا هو الحقل الجديد (اختياري)

  MoodEntry({
    required this.id,
    required this.mood,
    required this.note,
    required this.date,
    required this.icon,
    this.imageUrl, // <--- هنا
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood,
      'note': note,
      'date': date.toIso8601String(),
      'icon': icon,
      'imageUrl': imageUrl, // <--- وهنا
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      mood: map['mood'],
      note: map['note'],
      date: DateTime.parse(map['date']),
      icon: map['icon'],
      imageUrl: map['imageUrl'], // <--- وهنا
    );
  }
}