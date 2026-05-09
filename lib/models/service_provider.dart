import 'package:flutter/material.dart';
import '../core/enums.dart';
import '../core/mappers.dart';
import 'review.dart';

class ServiceProvider {
  final String id;
  final String name;
  final String category;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final ProviderStatus status;
  final double pricePerHour;
  final int experienceYears;
  final String bio;
  final String imageInitial;
  final Color avatarColor;
  final bool isVerified;
  final double totalEarnings;
  final int completedJobs;
  final List<Review> reviews;

  ServiceProvider({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.status,
    required this.pricePerHour,
    required this.experienceYears,
    required this.bio,
    required this.imageInitial,
    required this.avatarColor,
    this.isVerified = true,
    this.totalEarnings = 0.0,
    this.completedJobs = 0,
    List<Review>? reviews,
  }) : reviews = reviews ?? [];

  factory ServiceProvider.fromJson(Map<String, dynamic> json) {
    return ServiceProvider(
      id: json['id'],
      name: json['profiles']?['name'] ?? json['name'] ?? '',
      category: json['categories']?['name'] ?? json['category_id'] ?? '',
      rating: (json['rating'] ?? 5.0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
      distanceKm: (json['distance_km'] ?? 0.0).toDouble(),
      status: ProviderStatus.values.firstWhere(
        (e) => e.name == (json['status'] ?? 'available'),
        orElse: () => ProviderStatus.available,
      ),
      pricePerHour: (json['price_per_hour'] ?? 0.0).toDouble(),
      experienceYears: json['experience_years'] ?? 0,
      bio: json['bio'] ?? '',
      imageInitial: json['image_initial'] ?? '',
      avatarColor: ColorMapper.fromHex(json['avatar_color_hex'] ?? '#1A73E8'),
      isVerified: json['is_verified'] ?? true,
      totalEarnings: (json['total_earnings'] ?? 0.0).toDouble(),
      completedJobs: json['completed_jobs'] ?? 0,
      reviews: (json['reviews'] as List?)
              ?.map((r) => Review.fromJson(r))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rating': rating,
      'review_count': reviewCount,
      'distance_km': distanceKm,
      'status': status.name,
      'price_per_hour': pricePerHour,
      'experience_years': experienceYears,
      'bio': bio,
      'image_initial': imageInitial,
      'avatar_color_hex': ColorMapper.toHex(avatarColor),
      'is_verified': isVerified,
      'total_earnings': totalEarnings,
      'completed_jobs': completedJobs,
    };
  }
}
