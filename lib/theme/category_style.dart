import 'package:flutter/material.dart';

import 'app_theme.dart';

// Her kategorinin simgesi ve renkleri tek yerde tutulur. Topluluk simgesi
// (ClubMark) ve etkinlik görseli (EventArtwork) buradan okur.
({IconData icon, Color ink, Color accent, Color background}) categoryStyle(
  String category,
) {
  return switch (category) {
    'technology' => (
      icon: Icons.terminal_rounded,
      ink: AppTheme.navy,
      accent: const Color(0xFF4A5FB8),
      background: const Color(0xFFE8ECFA),
    ),
    'arts' => (
      icon: Icons.photo_camera_outlined,
      ink: AppTheme.red,
      accent: const Color(0xFFD9695A),
      background: const Color(0xFFF7E4E3),
    ),
    'sports' => (
      icon: Icons.sports_volleyball_outlined,
      ink: const Color(0xFF674719),
      accent: const Color(0xFFB88A35),
      background: AppTheme.mutedGold,
    ),
    _ => (
      icon: Icons.groups_outlined,
      ink: AppTheme.navy,
      accent: const Color(0xFF8A7340),
      background: AppTheme.mutedGold,
    ),
  };
}
