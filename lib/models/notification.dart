import 'package:flutter/material.dart';
import '../core/mappers.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final bool isRead;
  final IconData icon;
  final Color color;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
    required this.icon,
    required this.color,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      time: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      isRead: json['is_read'] ?? false,
      icon: IconMapper.getIcon(json['icon_name'] ?? 'notifications'),
      color: ColorMapper.fromHex(json['color_hex'] ?? '#1A73E8'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'is_read': isRead,
      'icon_name': IconMapper.getIconName(icon),
      'color_hex': ColorMapper.toHex(color),
    };
  }
}
