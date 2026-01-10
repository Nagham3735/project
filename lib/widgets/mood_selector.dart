import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  final String selectedMood;
  final Function(String mood, String icon) onMoodSelected;

  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onMoodSelected,
  });

  final List<Map<String, String>> _moods = const [
    {'label': 'Happy', 'icon': '😊'},
    {'label': 'Sad', 'icon': '😢'},
    {'label': 'Angry', 'icon': '😡'},
    {'label': 'Excited', 'icon': '🤩'},
    {'label': 'Tired', 'icon': '😴'},
    {'label': 'Relaxed', 'icon': '😌'},
  ];

  @override
  Widget build(BuildContext context) {
    // قمنا بزيادة الارتفاع هنا إلى 130 لضمان عدم ظهور الخط الأصفر
    return SizedBox(
      height: 130, 
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _moods.length,
        itemBuilder: (context, index) {
          final mood = _moods[index];
          final isSelected = mood['label'] == selectedMood;

          return GestureDetector(
            onTap: () {
              onMoodSelected(mood['label']!, mood['icon']!);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              // قللنا الحشو الداخلي قليلاً
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.teal.withOpacity(0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isSelected ? Border.all(color: Colors.teal, width: 2) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mood['icon']!,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    mood['label']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.teal : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}