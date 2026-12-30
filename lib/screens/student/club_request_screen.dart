import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/club.dart';
import '../../models/club_request.dart';
import '../../models/user_profile.dart';
import '../../services/club_request_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';

// Topluluk başkanlığı başvurusu ve başvurunun durumu.
class ClubRequestScreen extends StatelessWidget {
  const ClubRequestScreen({
    required this.profile,
    required this.clubs,
    required this.service,
    super.key,
  });

  final UserProfile profile;
  final List<Club> clubs;
  final ClubRequestService service;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Başkanlık başvurusu')),
    body: StudentPage(
      maxWidth: 600,
      child: LiveData<ClubRequest?>(
        open: () => service.watchMine(profile.uid),
        builder: (context, request) {
          if (request != null && request.status != RequestStatus.rejected) {
            return AppCard(
              child: ListTile(
                leading: Icon(
                  request.status == RequestStatus.approved
                      ? Icons.verified_outlined
                      : Icons.hourglass_top,
                ),
                title: Text(request.status.label),
                subtitle: Text(
                  request.status == RequestStatus.approved
                      ? '${request.clubName} için yönetim paneli Profil '
                            'ekranında.'
                      : '${request.clubName}. Sistem yöneticisi danışman '
                            'hocayla doğrulayacak.',
                ),
              ),
            );
          }
          return _RequestForm(
            profile: profile,
            clubs: clubs,
            service: service,
            previous: request,
          );
        },
      ),
    ),
  );
}

class _RequestForm extends StatefulWidget {
  const _RequestForm({
    required this.profile,
    required this.clubs,
    required this.service,
    this.previous,
  });

  final UserProfile profile;
  final List<Club> clubs;
  final ClubRequestService service;
  // Reddedilen başvuru; alanlar onunla dolu gelir.
  final ClubRequest? previous;

  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  final _formKey = GlobalKey<FormState>();
  late final _previous = widget.previous;
  late final _name = TextEditingController(text: _previous?.clubName);
  late final _description = TextEditingController(text: _previous?.description);
  late final _contact = TextEditingController(text: _previous?.contact);
  late final _advisor = TextEditingController(text: _previous?.advisorName);
  late final _advisorEmail = TextEditingController(
    text: _previous?.advisorEmail,
  );
  late var _category = _previous?.category ?? EventCategory.technology.name;
  // null: yeni topluluk açılacak.
  String? _clubId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _contact,
      _advisor,
      _advisorEmail,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final club = widget.clubs.where((item) => item.id == _clubId).firstOrNull;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await waitForWrite(
        context,
        widget.service.submit(
          ClubRequest(
            userId: widget.profile.uid,
            displayName: widget.profile.displayName,
            email: widget.profile.email,
            clubId: club?.id,
            clubName: club?.name ?? _name.text.trim(),
            category: club?.category ?? _category,
            description: club?.description ?? _description.text.trim(),
            contact: club?.contact ?? _contact.text.trim(),
            advisorName: _advisor.text.trim(),
            advisorEmail: _advisorEmail.text.trim(),
          ),
        ),
      );
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final isNew = _clubId == null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_previous case final old?) ...[
            Text(
              'Önceki başvurun reddedildi: ${old.rejectReason}',
              style: const TextStyle(color: AppTheme.red),
            ),
            gap,
          ],
          DropdownButtonFormField<String?>(
            initialValue: _clubId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Topluluk'),
            items: [
              const DropdownMenuItem(child: Text('Yeni topluluk açmak')),
              for (final club in widget.clubs)
                DropdownMenuItem(value: club.id, child: Text(club.name)),
            ],
            onChanged: (value) => setState(() => _clubId = value),
          ),
          gap,
          if (isNew) ...[
            AppTextField(
              label: 'Topluluk adı',
              controller: _name,
              validator: (value) =>
                  validateText(value, 'Topluluk adı', min: 3, max: 80),
            ),
            gap,
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final category in EventCategory.values)
                  DropdownMenuItem(
                    value: category.name,
                    child: Text(category.label),
                  ),
              ],
              onChanged: (value) => _category = value!,
            ),
            gap,
            AppTextField(
              label: 'Açıklama',
              controller: _description,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => validateText(value, 'Açıklama', max: 1000),
            ),
            gap,
            AppTextField(
              label: 'İletişim bilgisi',
              controller: _contact,
              textCapitalization: TextCapitalization.none,
              validator: (value) => validateText(value, 'İletişim bilgisi'),
            ),
            gap,
          ],
          AppTextField(
            label: 'Danışman hocanın adı',
            controller: _advisor,
            validator: (value) =>
                validateText(value, 'Danışman adı', min: 3, max: 80),
          ),
          gap,
          AppTextField(
            label: 'Danışman e-postası',
            controller: _advisorEmail,
            keyboardType: TextInputType.emailAddress,
            textCapitalization: TextCapitalization.none,
            validator: validateEmail,
          ),
          if (_error case final message?) ...[
            gap,
            Text(message, style: const TextStyle(color: AppTheme.red)),
          ],
          gap,
          AppButton(
            label: 'Başvuruyu gönder',
            loading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
