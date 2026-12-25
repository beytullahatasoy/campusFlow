import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../theme/app_theme.dart';

class EventArtwork extends StatelessWidget {
  const EventArtwork(this.category, {this.height = 132, super.key});

  final EventCategory category;
  final double height;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (category) {
      EventCategory.technology => (
        const Color(0xFFE8ECFA),
        AppTheme.navy,
        Icons.terminal_rounded,
      ),
      EventCategory.arts => (
        const Color(0xFFF7E4E3),
        AppTheme.red,
        Icons.photo_camera_outlined,
      ),
      EventCategory.sports => (
        AppTheme.mutedGold,
        const Color(0xFF674719),
        Icons.sports_volleyball_outlined,
      ),
    };

    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: background),
            Positioned(
              right: -36,
              top: -76,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: foreground.withValues(alpha: 0.12),
                    width: 24,
                  ),
                ),
              ),
            ),
            Positioned(
              left: -36,
              bottom: -54,
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: foreground.withValues(alpha: 0.08),
                ),
              ),
            ),
            Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(icon, color: foreground, size: 36),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
