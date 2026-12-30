import 'package:flutter/material.dart';

import '../services/follow_service.dart';
import '../utils/error_messages.dart';
import '../utils/slow_write.dart';
import 'app_button.dart';
import 'live_data.dart';

// Üye olmadan topluluğu takip etme. Onay gerektirmez, yetki vermez.
class FollowButton extends StatelessWidget {
  const FollowButton({
    required this.clubId,
    required this.userId,
    required this.service,
    super.key,
  });

  final String clubId;
  final String userId;
  final FollowService service;

  @override
  Widget build(BuildContext context) => LiveData<Set<String>>(
    open: () => service.watch(userId),
    builder: (context, followed) {
      final following = followed.contains(clubId);
      return Align(
        alignment: Alignment.centerLeft,
        child: AppButton(
          label: following ? 'Takibi bırak' : 'Takip et',
          outlined: following,
          leading: const Icon(Icons.notifications_none, size: 18),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await waitForWrite(
                context,
                (following
                    ? service.unfollow(userId, clubId)
                    : service.follow(userId, clubId)),
              );
            } catch (error) {
              messenger.showSnackBar(
                SnackBar(content: Text(errorMessage(error))),
              );
            }
          },
        ),
      );
    },
  );
}
