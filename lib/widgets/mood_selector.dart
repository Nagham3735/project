// lib/widgets/mood_selector.dart
import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  final String selectedMood;
  final Function(String) onSelected;

  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onSelected,
  });

  final List<String> moods = const ['Happy', 'Sad', 'Angry', 'Neutral', 'Tired'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView( // لجعلها قابلة للسحب إذا كانت الشاشة صغيرة
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: moods.map((mood) {
          final isSelected = selectedMood == mood;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: ChoiceChip(
              label: Text(_getEmoji(mood)),
              selected: isSelected,
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              onSelected: (bool selected) {
                if (selected) {
                  onSelected(mood);
                }
              },
              labelStyle: const TextStyle(fontSize: 24),
              padding: const EdgeInsets.all(12),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _getEmoji(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy': return '😊';
      case 'sad': return '😔';
      case 'angry': return '😡';
      case 'neutral': return '😐';
      case 'tired': return '😴';
      default: return '❓';
    }
  }
}