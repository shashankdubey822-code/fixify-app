import 'package:flutter/material.dart';

class IconMapper {
  static IconData getIcon(String name) {
    switch (name) {
      case 'electrical_services': return Icons.electrical_services;
      case 'plumbing': return Icons.plumbing;
      case 'cleaning_services': return Icons.cleaning_services;
      case 'build': return Icons.build;
      case 'format_paint': return Icons.format_paint;
      case 'ac_unit': return Icons.ac_unit;
      case 'bug_report': return Icons.bug_report;
      case 'security': return Icons.security;
      case 'person': return Icons.person;
      case 'engineering': return Icons.engineering;
      case 'home': return Icons.home;
      case 'calendar_today': return Icons.calendar_today;
      case 'smart_toy': return Icons.smart_toy;
      case 'notifications': return Icons.notifications;
      case 'check_circle': return Icons.check_circle;
      case 'star': return Icons.star;
      case 'local_offer': return Icons.local_offer;
      default: return Icons.help_outline;
    }
  }

  static String getIconName(IconData icon) {
    if (icon == Icons.electrical_services) return 'electrical_services';
    if (icon == Icons.plumbing) return 'plumbing';
    if (icon == Icons.cleaning_services) return 'cleaning_services';
    if (icon == Icons.build) return 'build';
    if (icon == Icons.format_paint) return 'format_paint';
    if (icon == Icons.ac_unit) return 'ac_unit';
    if (icon == Icons.bug_report) return 'bug_report';
    if (icon == Icons.security) return 'security';
    return 'help_outline';
  }
}

class ColorMapper {
  static Color fromHex(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF' + hex;
    }
    return Color(int.parse(hex, radix: 16));
  }

  static String toHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').toUpperCase().substring(2)}';
  }
}
