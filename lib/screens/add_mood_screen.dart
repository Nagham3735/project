import 'dart:io';
import 'dart:typed_data'; // ضرورية جداً
import 'dart:convert'; // ضرورية للتحويل
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/mood_entry.dart';
import '../providers/mood_provider.dart';
import '../widgets/mood_selector.dart';
import '../widgets/custom_text_field.dart';

class AddMoodScreen extends ConsumerStatefulWidget {
  final MoodEntry? moodToEdit;

  const AddMoodScreen({super.key, this.moodToEdit});

  @override
  ConsumerState<AddMoodScreen> createState() => _AddMoodScreenState();
}

class _AddMoodScreenState extends ConsumerState<AddMoodScreen> {
  String _selectedMood = 'Happy';
  String _selectedIcon = '😊';
  final TextEditingController _noteController = TextEditingController();
  
  // متغير لتخزين بيانات الصورة
  Uint8List? _selectedImageBytes; 
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.moodToEdit != null) {
      _selectedMood = widget.moodToEdit!.mood;
      _selectedIcon = widget.moodToEdit!.icon;
      _noteController.text = widget.moodToEdit!.note;
      
      // إذا كان هناك صورة قديمة محفوظة كنص، نعيد تحويلها لعرضها
      if (widget.moodToEdit!.imageUrl != null && widget.moodToEdit!.imageUrl!.isNotEmpty) {
        try {
          _selectedImageBytes = base64Decode(widget.moodToEdit!.imageUrl!);
        } catch (e) {
          print("Error decoding old image: $e");
        }
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 25, // الجودة مقبولة
      maxWidth: 600,    // مهم جداً: نجبر الصورة ألا يتجاوز عرضها 600 بكسل
      maxHeight: 600,   // مهم جداً: نجبر الصورة ألا يتجاوز طولها 600 بكسل
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      
      // فحص أمان إضافي: إذا كان حجم الصورة ما زال كبيراً جداً ننبه المستخدم
      if (bytes.lengthInBytes > 900000) { // 900KB
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image is still too big, please choose a smaller one.')),
        );
        return;
      }

      setState(() {
        _selectedImageBytes = bytes;
      });
    }
  }

  Future<void> _saveMood() async {
    if (_noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write how you are feeling!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // تحويل الصورة إلى نص طويل (Base64)
      String? imageBase64String;
      if (_selectedImageBytes != null) {
        imageBase64String = base64Encode(_selectedImageBytes!);
      }

      final newMood = MoodEntry(
        id: widget.moodToEdit?.id ?? const Uuid().v4(),
        mood: _selectedMood,
        note: _noteController.text,
        date: widget.moodToEdit?.date ?? DateTime.now(),
        icon: _selectedIcon,
        imageUrl: imageBase64String, // نمرر النص هنا بدلاً من الرابط
      );

      if (widget.moodToEdit != null) {
        await ref.read(moodProvider.notifier).updateMood(newMood);
      } else {
        await ref.read(moodProvider.notifier).addMood(newMood);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving mood: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.moodToEdit != null ? 'Edit Mood' : 'Add Mood')),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // اختيار المزاج
                  MoodSelector(
                    selectedMood: _selectedMood,
                    onMoodSelected: (mood, icon) {
                      setState(() {
                        _selectedMood = mood;
                        _selectedIcon = icon;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // منطقة الصورة (معدلة لتعرض من الذاكرة Memory)
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey),
                        image: _selectedImageBytes != null
                            ? DecorationImage(
                                image: MemoryImage(_selectedImageBytes!), // عرض من الذاكرة
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selectedImageBytes == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                                Text("Add Photo (Optional)"),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // حقل النص
                  CustomTextField(
                    controller: _noteController, 
                    hint: "How are you feeling?",
                  ),
                  const SizedBox(height: 30),

                  // زر الحفظ
                  ElevatedButton.icon(
                    onPressed: _saveMood,
                    icon: const Icon(Icons.check),
                    label: const Text("Save Mood"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}