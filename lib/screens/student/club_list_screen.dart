import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../utils/turkish_search.dart';
import '../../widgets/category_filter.dart';
import '../../widgets/club_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/student_page.dart';

class ClubListScreen extends StatefulWidget {
  const ClubListScreen({required this.clubs, required this.onClub, super.key});

  final List<Club> clubs;
  final ValueChanged<Club> onClub;

  @override
  State<ClubListScreen> createState() => _ClubListScreenState();
}

class _ClubListScreenState extends State<ClubListScreen> {
  String? _category;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.clubs
        .where(
          (club) =>
              (_category == null || club.category == _category) &&
              turkishSearchKey(club.name).contains(_query),
        )
        .toList();

    return StudentPage(
      title: 'Topluluklar',
      description: 'İlgi alanına uygun öğrenci topluluklarını keşfet.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onChanged: (value) =>
                setState(() => _query = turkishSearchKey(value)),
            decoration: const InputDecoration(
              labelText: 'Topluluk adıyla ara',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 14),
          CategoryFilter(
            categories: widget.clubs.map((club) => club.category).toSet(),
            selected: _category,
            onChanged: (category) => setState(() => _category = category),
          ),
          const SizedBox(height: 18),
          if (matches.isEmpty)
            const EmptyState(message: 'Aramana uygun topluluk bulunamadı.')
          else
            for (final club in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ClubCard(
                  club: club,
                  showDescription: true,
                  onTap: () => widget.onClub(club),
                ),
              ),
        ],
      ),
    );
  }
}
