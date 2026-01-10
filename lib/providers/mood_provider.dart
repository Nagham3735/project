import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/mood_entry.dart';

final moodProvider = StateNotifierProvider<MoodNotifier, List<MoodEntry>>((ref) {
  return MoodNotifier();
});

class MoodNotifier extends StateNotifier<List<MoodEntry>> {
  MoodNotifier() : super([]) {
    loadMoods();
  }

  // دالة تحميل البيانات
  Future<void> loadMoods() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('moods')
        .where('userId', isEqualTo: user.uid)
        .orderBy('date', descending: true)
        .get();

    state = snapshot.docs.map((doc) {
      // 1. التعديل هنا لحل مشكلة fromMap
      final data = doc.data();
      data['id'] = doc.id; // نضيف الـ ID يدوياً للبيانات قبل إرسالها للمودل
      return MoodEntry.fromMap(data);
    }).toList();
  }

  // دالة الإضافة
  Future<void> addMood(MoodEntry mood) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = await FirebaseFirestore.instance.collection('moods').add({
      ...mood.toMap(),
      'userId': user.uid,
    });

    // 2. التعديل هنا لحل مشكلة icon
    final newMood = MoodEntry(
      id: docRef.id,
      mood: mood.mood,
      note: mood.note,
      date: mood.date,
      imageUrl: mood.imageUrl,
      icon: mood.icon, // أضفنا الأيقونة لأنها مطلوبة
    );
    
    state = [newMood, ...state];
  }

  // دالة الحذف (التي تحل المشكلة الأصلية)
  Future<void> deleteMood(String moodId) async {
    try {
      // الحذف من فايربيس
      await FirebaseFirestore.instance.collection('moods').doc(moodId).delete();

      // الحذف من التطبيق
      state = state.where((mood) => mood.id != moodId).toList();
    } catch (e) {
      print("Error deleting mood: $e");
    }
  }

  // دالة التعديل
  Future<void> updateMood(MoodEntry updatedMood) async {
    try {
      await FirebaseFirestore.instance
          .collection('moods')
          .doc(updatedMood.id)
          .update(updatedMood.toMap());

      state = state.map((mood) {
        return mood.id == updatedMood.id ? updatedMood : mood;
      }).toList();
    } catch (e) {
      print("Error updating mood: $e");
    }
  }
}


