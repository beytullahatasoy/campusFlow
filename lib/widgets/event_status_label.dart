import 'package:flutter/material.dart';

import '../models/campus_event.dart';
import '../theme/app_theme.dart';

class EventStatusLabel extends StatelessWidget {
  const EventStatusLabel(this.status, {super.key});

  final EventStatus status;

  @override
  Widget build(BuildContext context) {
    final cancelled = status == EventStatus.cancelled;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: cancelled ? const Color(0xFFF7E4E3) : const Color(0xFFE8ECFA),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          status.label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: cancelled ? AppTheme.red : AppTheme.navy),
        ),
      ),
    );
  }
}
