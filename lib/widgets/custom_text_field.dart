import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint; // هذا هو الاسم الذي كانت تشتكي منه الشاشة

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hint, // تأكدنا أنه مطلوب هنا
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: hint, // نستخدمه هنا
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark 
            ? Colors.grey[800] 
            : Colors.grey[100],
      ),
    );
  }
}