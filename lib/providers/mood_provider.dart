import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/mood_entry.dart';


class MoodNotifier extends StateNotifier<List<MoodEntry>> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  MoodNotifier() : super([]) {
    _loadMoods();
  }

  void _loadMoods() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      state = [];
      return;
    }

    db.collection('moods')
        .where('userId', isEqualTo: user.uid)
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      final List<MoodEntry> loadedMoods = snapshot.docs.map((doc) {
        return MoodEntry.fromMap(doc.data());
      }).toList();
      state = loadedMoods;
    });
  }

  // دالة الإضافة
  Future<void> addMood(MoodEntry mood) async {
    try {
      await db.collection('moods').doc(mood.id).set(mood.toMap());
    } catch (e) {
      // Error handling
    }
  }

  // دالة التعديل (الجديدة)
  Future<void> updateMood(MoodEntry mood) async {
    try {
      await db.collection('moods').doc(mood.id).update(mood.toMap());
    } catch (e) {
      // Error handling
    }
  }

  // دالة الحذف
  Future<void> deleteMood(String id) async {
    await db.collection('moods').doc(id).delete();
  }
}

final moodProvider = StateNotifierProvider.autoDispose<MoodNotifier, List<MoodEntry>>((ref) {
  return MoodNotifier();
});


