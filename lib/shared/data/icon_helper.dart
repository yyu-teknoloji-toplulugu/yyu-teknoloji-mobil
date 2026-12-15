import 'package:flutter/material.dart';

/// Görsel kapak ve kartlar için ikon eşleyici.
IconData resolveTechIcon(String key) {
  return switch (key) {
    'hackathon' => Icons.memory_rounded,
    'flutter' => Icons.phone_android_rounded,
    'security' => Icons.shield_outlined,
    'career' => Icons.rocket_launch_rounded,
    'backend' => Icons.dns_rounded,
    'community' => Icons.groups_rounded,
    'ai' => Icons.auto_awesome_rounded,
    'news' => Icons.campaign_rounded,
    _ => Icons.code_rounded,
  };
}

/// Kriptografik token'ın ön/arka karakterlerini maskeli doğrulama kodu olarak biçimlendirir.
String formatMaskedVerificationCode(String token) {
  final clean = token.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
  if (clean.length <= 10) return clean;
  final prefix = clean.substring(clean.length - 10, clean.length - 6);
  final suffix = clean.substring(clean.length - 4);
  return '$prefix •••• $suffix';
}
