import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart'; // لا تنسي الاستيراد
import '../models/mood_entry.dart';

class MoodCard extends StatelessWidget {
  final MoodEntry entry;

  const MoodCard({super.key, required this.entry});

  // دالة مساعدة لاختيار اللون والأيقونة
  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'Happy': return Colors.green;
      case 'Sad': return Colors.blue;
      case 'Angry': return Colors.red;
      case 'Excited': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getMoodColor(entry.mood).withOpacity(0.2),
          child: Icon(Icons.emoji_emotions, color: _getMoodColor(entry.mood)),
        ),
        title: Text(
          entry.mood,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.note.isNotEmpty) Text(entry.note),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, y - h:mm a').format(entry.date),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        // --- زر المشاركة (الميزة المتقدمة 2) ---
        trailing: IconButton(
          icon: const Icon(Icons.share, color: Colors.blueGrey),
          onPressed: () {
            // نص الرسالة التي ستشارك
            final textToShare = "I felt ${entry.mood} today! 📝 Note: ${entry.note}";
            Share.share(textToShare);
          },
        ),
      ),
    );
  }
}