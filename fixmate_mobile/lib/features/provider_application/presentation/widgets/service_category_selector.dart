import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../categories/data/models/category_model.dart';

class ServiceCategorySelector extends StatelessWidget {
  const ServiceCategorySelector({
    super.key,
    required this.categories,
    required this.selectedIds,
    required this.onChanged,
  });

  final List<CategoryModel> categories;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.sm,
      children: categories.map((category) {
        final selected = selectedIds.contains(category.id);
        return FilterChip(
          selected: selected,
          avatar: Icon(category.iconData, size: 18),
          label: Text(category.name, style: AppTextStyles.bodySmall),
          selectedColor: AppColors.primary.withValues(alpha: 0.14),
          onSelected: (value) {
            final next = {...selectedIds};
            value ? next.add(category.id) : next.remove(category.id);
            onChanged(next);
          },
        );
      }).toList(),
    );
  }
}
