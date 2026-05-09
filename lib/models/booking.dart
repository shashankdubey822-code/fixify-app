import 'package:flutter/material.dart';
import '../core/enums.dart';

class Booking {
  final String id;
  final String customerId;
  final String providerId;
  final String providerName;
  final String service;
  final DateTime scheduledDate;
  final TimeOfDay scheduledTime;
  final BookingStatus status;
  final double totalAmount;
  final String? userNote;
  final double? userRating;
  final String? userReview;
  final DateTime? createdAt;

  Booking({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.providerName,
    required this.service,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.status,
    required this.totalAmount,
    this.userNote,
    this.userRating,
    this.userReview,
    this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final scheduledAt = DateTime.parse(json['scheduled_at']);
    return Booking(
      id: json['id'],
      customerId: json['customer_id'] ?? '',
      providerId: json['provider_id'] ?? '',
      providerName: json['providers']?['profiles']?['name'] ?? json['provider_name'] ?? 'Provider',
      service: json['service_category'] ?? '',
      scheduledDate: scheduledAt,
      scheduledTime: TimeOfDay(hour: scheduledAt.hour, minute: scheduledAt.minute),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == (json['status'] ?? 'pending'),
        orElse: () => BookingStatus.pending,
      ),
      totalAmount: (json['total_amount'] ?? 0.0).toDouble(),
      userNote: json['user_note'],
      userRating: json['user_rating'] != null ? (json['user_rating'] as num).toDouble() : null,
      userReview: json['user_review'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final scheduledAt = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      scheduledTime.hour,
      scheduledTime.minute,
    );
    return {
      if (id.length > 10) 'id': id, // Only include if it looks like a UUID, not a mock ID
      'customer_id': customerId,
      'provider_id': providerId,
      'service_category': service,
      'scheduled_at': scheduledAt.toIso8601String(),
      'status': status.name,
      'total_amount': totalAmount,
      'user_note': userNote,
      'user_rating': userRating,
      'user_review': userReview,
    };
  }

  Booking copyWith({
    String? id,
    String? customerId,
    String? providerId,
    String? providerName,
    String? service,
    DateTime? scheduledDate,
    TimeOfDay? scheduledTime,
    BookingStatus? status,
    double? totalAmount,
    String? userNote,
    double? userRating,
    String? userReview,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      service: service ?? this.service,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      userNote: userNote ?? this.userNote,
      userRating: userRating ?? this.userRating,
      userReview: userReview ?? this.userReview,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
