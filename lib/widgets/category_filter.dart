import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../theme/app_theme.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final Iterable<String> categories;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final category in <String?>[null, ...categories])
          ChoiceChip(
            label: Text(
              category == null ? 'Tümü' : EventCategory.labelOf(category),
            ),
            selected: category == selected,
            selectedColor: AppTheme.navy,
            backgroundColor: AppTheme.white,
            checkmarkColor: AppTheme.white,
            labelStyle: TextStyle(
              color: category == selected ? AppTheme.white : AppTheme.navy,
            ),
            side: const BorderSide(color: AppTheme.border),
            onSelected: (_) => onChanged(category),
          ),
      ],
    );
  }
}
