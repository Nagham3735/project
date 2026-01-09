class MoodEntry {
  final String id;
  final String mood;
  final String note;
  final DateTime date;
  final String userId; 

  MoodEntry({
    required this.id,
    required this.mood,
    required this.note,
    required this.date,
    required this.userId, 
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood,
      'note': note,
      'date': date.millisecondsSinceEpoch,
      'userId': userId, 
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'] ?? '',
      mood: map['mood'] ?? 'Neutral',
      note: map['note'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      userId: map['userId'] ?? '', 
    );
  }
}