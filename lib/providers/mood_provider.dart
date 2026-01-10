import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/mood_entry.dart';

// هذا هو "المزود" الذي ستراقبه الشاشة الرئيسية
final moodProvider = StateNotifierProvider<MoodNotifier, List<MoodEntry>>((ref) {
  return MoodNotifier();
});

class MoodNotifier extends StateNotifier<List<MoodEntry>> {
  MoodNotifier() : super([]) {
    _loadMoods();
  }

  // دالة لجلب البيانات بشكل مستمر
  void _loadMoods() {
    FirebaseFirestore.instance
        .collection('moods') // تأكدي أن الاسم هنا يطابق الموجود في فايربيس
        .orderBy('date', descending: true) // ترتيب حسب التاريخ (الأحدث أولاً)
        .snapshots()
        .listen((snapshot) {
      // تحويل البيانات القادمة من فايربيس إلى قائمة moods
      final moods = snapshot.docs.map((doc) {
        final data = doc.data();
        // ضمان وجود ID
        data['id'] = doc.id; 
        return MoodEntry.fromMap(data);
      }).toList();

      // تحديث الحالة لتظهر في الشاشة
      state = moods;
    }, onError: (error) {
      print("Error loading moods: $error");
    });
  }

  // دالة الإضافة (موجودة للتأكيد)
  Future<void> addMood(MoodEntry mood) async {
    await FirebaseFirestore.instance.collection('moods').add(mood.toMap());
  }

  // دالة التعديل
  Future<void> updateMood(MoodEntry mood) async {
    // نبحث عن المستند الذي يملك نفس الـ ID ونحدثه
    // ملاحظة: بما أننا نستخدم Auto-ID من فايربيس، سنبحث عن طريق الحقل id المخزن
    final snapshot = await FirebaseFirestore.instance
        .collection('moods')
        .where('id', isEqualTo: mood.id)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.update(mood.toMap());
    }
  }

  // دالة الحذف
  Future<void> deleteMood(String id) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('moods')
        .where('id', isEqualTo: id)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}


