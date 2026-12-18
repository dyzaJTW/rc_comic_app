import 'package:flutter/material.dart';

/// Strict dark-mode brand color palette for the RC comic/webtoon reader app.
abstract final class AppColors {
  /// Jet Black primary scaffold/canvas background (#050505).
  static const Color background = Color(0xFF050505);

  /// Dark Charcoal card and elevated container surface (#141414).
  static const Color surface = Color(0xFF141414);

  /// Wireframe image slot fill (#1A1A1A).
  static const Color placeholderFill = Color(0xFF1A1A1A);

  /// Vibrant Hot Pink primary brand accent (#FF3B9A).
  static const Color primary = Color(0xFFFF3B9A);

  /// Soft Cool Grey primary text and icon color (#D9D9D9).
  static const Color textPrimary = Color(0xFFD9D9D9);

  /// Muted grey for secondary metadata, timestamps, and subtle icons.
  static const Color textSecondary = Color(0xFF8C8C8C);

  /// Subtle dark hairline border and divider color (#333333).
  static const Color border = Color(0xFF333333);

  /// High-contrast foreground used on primary accent fills.
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Error state accent suitable for dark backgrounds.
  static const Color error = Color(0xFFFF5252);
}
