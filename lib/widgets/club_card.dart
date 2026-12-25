import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../models/club.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

class ClubCard extends StatelessWidget {
  const ClubCard({
    required this.club,
    required this.onTap,
    this.showDescription = false,
    super.key,
  });

  final Club club;
  final VoidCallback onTap;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClubMark(category: club.category),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    club.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    EventCategory.labelOf(club.category),
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                  if (showDescription) ...[
                    const SizedBox(height: 8),
                    Text(
                      club.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: AppTheme.navy),
          ],
        ),
      ),
    );
  }
}

class ClubMark extends StatelessWidget {
  const ClubMark({required this.category, this.size = 46, super.key});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, ink, background) = switch (category) {
      'technology' => (
        Icons.terminal_rounded,
        AppTheme.navy,
        const Color(0xFFE8ECFA),
      ),
      'arts' => (
        Icons.photo_camera_outlined,
        AppTheme.red,
        const Color(0xFFF7E4E3),
      ),
      'sports' => (
        Icons.sports_volleyball_outlined,
        const Color(0xFF674719),
        AppTheme.mutedGold,
      ),
      _ => (Icons.groups_outlined, AppTheme.navy, AppTheme.mutedGold),
    };
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        ),
        child: Icon(icon, color: ink, size: size * .49),
      ),
    );
  }
}
