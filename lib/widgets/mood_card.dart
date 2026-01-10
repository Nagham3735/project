import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/mood_entry.dart';
import 'dart:convert'; // ضرورية لفك التشفير

class MoodCard extends StatelessWidget {
  final MoodEntry entry;

  const MoodCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, y - h:mm a').format(entry.date);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal.withOpacity(0.1),
              child: Text(entry.icon, style: const TextStyle(fontSize: 24)),
            ),
            title: Text(entry.mood, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(dateStr),
            trailing: IconButton(
              icon: const Icon(Icons.share, color: Colors.teal),
              onPressed: () {
                Share.share('Feeling ${entry.mood} ${entry.icon}: ${entry.note}');
              },
            ),
          ),
          if (entry.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(alignment: Alignment.centerLeft, child: Text(entry.note)),
            ),
            
          // عرض الصورة (معدل لقراءة النص Base64)
          if (entry.imageUrl != null && entry.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  base64Decode(entry.imageUrl!), // هنا السحر: نحول النص لصورة
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 150, 
                      color: Colors.grey[200], 
                      child: Center(child: Text("Error loading image"))
                    );
                  },
                ),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}