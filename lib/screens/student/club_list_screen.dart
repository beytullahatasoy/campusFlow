import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../utils/turkish_search.dart';
import '../../widgets/category_filter.dart';
import '../../widgets/club_card.dart';
import '../../widgets/club_load_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/search_field.dart';
import '../../widgets/student_page.dart';

class ClubListScreen extends StatefulWidget {
  const ClubListScreen({
    required this.clubs,
    required this.onClub,
    this.loading = false,
    this.error,
    this.onRetry,
    super.key,
  });

  final List<Club> clubs;
  final ValueChanged<Club> onClub;
  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  State<ClubListScreen> createState() => _ClubListScreenState();
}

class _ClubListScreenState extends State<ClubListScreen> {
  final _search = TextEditingController();
  String? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matches = widget.clubs
        .where(
          (club) =>
              (_category == null || club.category == _category) &&
              matchesSearch(_search.text, [club.name, club.description]),
        )
        .toList();

    return StudentPage(
      title: 'Topluluklar',
      description: 'İlgi alanına uygun öğrenci topluluklarını keşfet.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchField(
            controller: _search,
            label: 'Topluluk adıyla ara',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          CategoryFilter(
            categories: widget.clubs.map((club) => club.category).toSet(),
            selected: _category,
            onChanged: (category) => setState(() => _category = category),
          ),
          const SizedBox(height: 18),
          if (widget.loading || widget.error != null)
            ClubLoadState(error: widget.error, onRetry: widget.onRetry)
          else if (widget.clubs.isEmpty)
            const EmptyState(message: 'Henüz topluluk eklenmedi.')
          else if (matches.isEmpty)
            const EmptyState(message: 'Aramana uygun topluluk bulunamadı.')
          else
            // Geniş ekranda iki sütun.
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 700 ? 2 : 1;
                final width =
                    (constraints.maxWidth - 12 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final club in matches)
                      SizedBox(
                        width: width,
                        child: ClubCard(
                          club: club,
                          showDescription: true,
                          onTap: () => widget.onClub(club),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
