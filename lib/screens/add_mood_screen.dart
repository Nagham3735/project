import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/mood_provider.dart';
import '../models/mood_entry.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

class AddMoodScreen extends ConsumerStatefulWidget {
  final MoodEntry? moodToEdit; 

  const AddMoodScreen({super.key, this.moodToEdit});

  @override
  ConsumerState<AddMoodScreen> createState() => _AddMoodScreenState();
}

class _AddMoodScreenState extends ConsumerState<AddMoodScreen> {
  String selectedMood = 'Happy';
  final _noteController = TextEditingController();

  final List<String> moods = ['Happy', 'Sad', 'Angry', 'Neutral', 'Excited'];

  @override
  void initState() {
    super.initState();
    if (widget.moodToEdit != null) {
      selectedMood = widget.moodToEdit!.mood;
      _noteController.text = widget.moodToEdit!.note;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _saveMood() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (widget.moodToEdit != null) {
      final updatedMood = MoodEntry(
        id: widget.moodToEdit!.id,
        mood: selectedMood,
        note: _noteController.text,
        date: widget.moodToEdit!.date,
        userId: user.uid,
      );
      ref.read(moodProvider.notifier).updateMood(updatedMood);
    } else {
      final newMood = MoodEntry(
        id: const Uuid().v4(),
        mood: selectedMood,
        note: _noteController.text,
        date: DateTime.now(),
        userId: user.uid,
      );
      ref.read(moodProvider.notifier).addMood(newMood);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.moodToEdit != null ? 'Edit Mood' : 'Add New Mood'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('How do you feel?', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: moods.map((mood) {
                return ChoiceChip(
                  label: Text(mood),
                  selected: selectedMood == mood,
                  onSelected: (selected) {
                    if (selected) setState(() => selectedMood = mood);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            
            // --- هنا استخدمنا الأداة رقم 4 (CustomTextField) ---
            CustomTextField(
              controller: _noteController,
              label: 'Note (Optional)',
              maxLines: 3,
            ),
            
            const SizedBox(height: 20),
            
            // --- هنا استخدمنا الأداة رقم 5 (PrimaryButton) ---
            PrimaryButton(
              text: widget.moodToEdit != null ? 'Update Mood' : 'Save Mood',
              icon: widget.moodToEdit != null ? Icons.update : Icons.save,
              onPressed: _saveMood,
            ),
          ],
        ),
      ),
    );
  }
}