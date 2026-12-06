import 'package:flutter/material.dart';

/// Brand tokens. Features use these instead of raw `Color(...)` values, so a
/// rebrand is a change to this file only.
class Brand {
  static const primary = Color(0xFF4F46E5);
  static const primaryDark = Color(0xFF3730A3);
  static const accent = Color(0xFFF59E0B);
  static const success = Color(0xFF16A34A);
  static const ink = Color(0xFF0F172A);
  static const inkSoft = Color(0xFF475569);
  static const paper = Color(0xFFF8FAFC);
  static const line = Color(0xFFE2E8F0);
  static const tint = Color(0xFFEEF2FF);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFF0F172A)],
  );
}
