import 'package:flutter/material.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.slug,
    this.icon,
    this.description,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String? slug;
  final String? icon;
  final String? description;
  final bool isActive;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Service',
      slug: json['slug']?.toString(),
      icon: json['icon']?.toString(),
      description: json['description']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  IconData get iconData {
    final key = (slug ?? icon ?? name).toLowerCase();
    if (key.contains('plumb')) return Icons.plumbing_outlined;
    if (key.contains('electric')) return Icons.electrical_services_outlined;
    if (key.contains('clean')) return Icons.cleaning_services_outlined;
    if (key.contains('ac')) return Icons.ac_unit_outlined;
    if (key.contains('mechanic')) return Icons.car_repair_outlined;
    if (key.contains('tutor')) return Icons.school_outlined;
    if (key.contains('paint')) return Icons.format_paint_outlined;
    if (key.contains('salon')) return Icons.spa_outlined;
    if (key.contains('it')) return Icons.computer_outlined;
    return Icons.home_repair_service_outlined;
  }
}
