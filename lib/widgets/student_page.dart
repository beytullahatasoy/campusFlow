import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StudentPage extends StatelessWidget {
  const StudentPage({
    required this.child,
    this.title,
    this.description,
    this.maxWidth = 1120,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? description;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        description!,
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                    ],
                    const SizedBox(height: 18),
                  ],
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {this.onSeeAll, super.key});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final heading = Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w800),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        heading,
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('Tümünü gör', textAlign: TextAlign.end),
          ),
      ],
    );
  }
}
