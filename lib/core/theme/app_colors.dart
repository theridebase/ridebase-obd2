import 'package:flutter/material.dart';

/// Ridebase OS design tokens — Deep Space & Neon Orange.
abstract final class AppColors {
  static const background = Color(0xFF0F172A);
  static const content1 = Color(0xFF1E293B);
  static const primary = Color(0xFFFF6B00);
  static const secondary = Color(0xFF06B6D4);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const neutral = Color(0xFF64748B);
  static const violet = Color(0xFFA78BFA);

  static const textPrimary = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);
  static const textTertiary = Color(0xFF64748B);

  static const border = Color(0x1AFFFFFF);
  static const borderStrong = Color(0x33FFFFFF);

  static Color soft(Color color, [double alpha = 0.12]) {
    return color.withValues(alpha: alpha);
  }
}
