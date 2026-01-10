import 'package:flutter/material.dart';

class FilterWidget extends StatelessWidget {
  final String? selectedFilter;
  final Function(String?) onSelected;

  const FilterWidget({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // قائمة المزاجات الثابتة
    final moods = ['Happy', 'Sad', 'Angry', 'Excited', 'Tired' ,'Relaxed'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // زر "الكل" (All)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: FilterChip(
              label: const Text('All'),
              selected: selectedFilter == null,
              onSelected: (bool selected) {
                // عند اختياره نرسل null لنلغي الفلتر
                onSelected(null);
              },
            ),
          ),
          // باقي الأزرار
          ...moods.map((moodType) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: FilterChip(
                label: Text(moodType),
                selected: selectedFilter == moodType,
                onSelected: (bool selected) {
                  // إذا تم اختياره نرسل اسمه، وإذا أُلغي نرسل null
                  onSelected(selected ? moodType : null);
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}