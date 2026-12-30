import 'package:flutter/material.dart';

import '../../models/membership.dart';
import '../../models/user_profile.dart';
import '../../services/membership_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/club_load_state.dart';

class ClubMembershipCard extends StatefulWidget {
  const ClubMembershipCard({
    required this.clubId,
    required this.profile,
    required this.service,
    super.key,
  });

  final String clubId;
  final UserProfile profile;
  final MembershipService service;

  @override
  State<ClubMembershipCard> createState() => _ClubMembershipCardState();
}

class _ClubMembershipCardState extends State<ClubMembershipCard> {
  late Stream<List<Membership>> _watch = widget.service.watchForUser(
    widget.profile.uid,
  );
  bool _busy = false;
  String? _error;

  Future<void> _apply(Membership? existing) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (existing == null) {
        await waitForWrite(
          context,
          widget.service.apply(
            clubId: widget.clubId,
            userId: widget.profile.uid,
            displayName: widget.profile.displayName,
          ),
        );
      } else {
        await waitForWrite(
          context,
          widget.service.changeStatus(existing, MembershipStatus.pending),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Membership>>(
    stream: _watch,
    builder: (context, snapshot) {
      if (!snapshot.hasData || snapshot.hasError) {
        return ClubLoadState(
          error: snapshot.error,
          onRetry: () => setState(() {
            _watch = widget.service.watchForUser(widget.profile.uid);
          }),
        );
      }
      final existing = snapshot.requireData
          .where((item) => item.clubId == widget.clubId)
          .firstOrNull;
      final status = existing?.status;
      final canApply =
          status == null ||
          status == MembershipStatus.rejected ||
          status == MembershipStatus.removed;
      return AppCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Üyelik', style: Theme.of(context).textTheme.titleMedium),
              if (status != null) ...[
                const SizedBox(height: 8),
                Text(status.label),
              ],
              if (canApply) ...[
                const SizedBox(height: 12),
                AppButton(
                  label: status == null ? 'Başvur' : 'Yeniden başvur',
                  loading: _busy,
                  onPressed: _busy ? null : () => _apply(existing),
                ),
              ],
              if (_error case final error?) ...[
                const SizedBox(height: 8),
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
