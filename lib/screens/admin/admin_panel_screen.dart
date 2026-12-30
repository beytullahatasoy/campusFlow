import 'package:flutter/material.dart';

import '../../models/club_request.dart';
import '../../services/club_request_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_action.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';

// Sistem yöneticisi: başkanlık başvurularını onaylar, reddeder, yetki kaldırır.
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({required this.service, super.key});

  final ClubRequestService service;

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  var _filter = RequestStatus.pending;
  final _busy = <String>{};

  Future<void> _run(ClubRequest request, Future<void> Function() action) async {
    if (!_busy.add(request.userId)) return;
    setState(() {});
    try {
      await waitForWrite(context, action());
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
      }
    } finally {
      _busy.remove(request.userId);
      if (mounted) setState(() {});
    }
  }

  Future<void> _approve(ClubRequest request) async {
    final confirmed = await confirmAction(
      context,
      title: 'Başvuru onaylansın mı?',
      message:
          '${request.displayName}, ${request.clubName} yöneticisi olacak. '
          'Danışman hocayla doğruladığından emin ol.',
      action: 'Onayla',
    );
    if (!confirmed || !mounted) return;
    await _run(request, () => widget.service.approve(request));
  }

  Future<void> _askReason(
    ClubRequest request,
    String title,
    Future<void> Function(ClubRequest, String) decide,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(title: title),
    );
    if (reason == null || !mounted) return;
    await _run(request, () => decide(request, reason));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sistem yönetimi')),
    body: StudentPage(
      maxWidth: 800,
      title: 'Başkanlık başvuruları',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final (status, label) in [
                (RequestStatus.pending, 'Bekleyen'),
                (RequestStatus.approved, 'Onaylanan'),
                (RequestStatus.rejected, 'Reddedilen'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _filter == status,
                  onSelected: (_) => setState(() => _filter = status),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LiveData<List<ClubRequest>>(
            open: widget.service.watchAll,
            builder: (context, all) {
              final requests = all.where((item) => item.status == _filter);
              if (requests.isEmpty) {
                return const EmptyState(message: 'Bu bölümde başvuru yok.');
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final request in requests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _card(request),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _card(ClubRequest request) {
    final busy = _busy.contains(request.userId);
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.displayName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(request.email, style: const TextStyle(color: AppTheme.muted)),
            const SizedBox(height: 8),
            Text(
              '${request.clubName}'
              '${request.clubId == null ? ' (yeni topluluk)' : ''}',
            ),
            Text(request.description),
            Text('İletişim: ${request.contact}'),
            SelectableText(
              'Danışman: ${request.advisorName} · ${request.advisorEmail}',
            ),
            if (request.status == RequestStatus.rejected)
              Text('Gerekçe: ${request.rejectReason}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (request.status == RequestStatus.pending) ...[
                  AppButton(
                    label: 'Onayla',
                    onPressed: busy ? null : () => _approve(request),
                  ),
                  AppButton(
                    label: 'Reddet',
                    outlined: true,
                    onPressed: busy
                        ? null
                        : () => _askReason(
                            request,
                            'Red gerekçesi',
                            widget.service.reject,
                          ),
                  ),
                ],
                if (request.status == RequestStatus.approved)
                  AppButton(
                    label: 'Yetkiyi kaldır',
                    outlined: true,
                    onPressed: busy
                        ? null
                        : () => _askReason(
                            request,
                            'Yetkiyi kaldırma gerekçesi',
                            widget.service.revoke,
                          ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title});

  final String title;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Form(
      key: _formKey,
      child: AppTextField(
        label: 'Gerekçe',
        controller: _reason,
        textCapitalization: TextCapitalization.sentences,
        validator: (value) => validateText(value, 'Gerekçe', max: 300),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            Navigator.of(context).pop(_reason.text.trim());
          }
        },
        child: const Text('Gönder'),
      ),
    ],
  );
}
