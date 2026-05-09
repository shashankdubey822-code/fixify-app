import 'package:flutter/material.dart';
import '../core/mappers.dart';

class ServiceCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int providersCount;

  ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.providersCount,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'],
      name: json['name'] ?? '',
      icon: IconMapper.getIcon(json['icon_name'] ?? ''),
      color: ColorMapper.fromHex(json['color_hex'] ?? '#000000'),
      providersCount: json['providers_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_name': IconMapper.getIconName(icon),
      'color_hex': ColorMapper.toHex(color),
      'providers_count': providersCount,
    };
  }
}
