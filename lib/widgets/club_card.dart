import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../models/club.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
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
    final style = categoryStyle(category);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [style.ink, style.accent],
          ),
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        ),
        child: Icon(style.icon, color: AppTheme.white, size: size * .49),
      ),
    );
  }
}
