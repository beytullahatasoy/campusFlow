import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../services/club_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/student_page.dart';

class ClubEditScreen extends StatefulWidget {
  const ClubEditScreen({required this.club, required this.service, super.key});

  final Club club;
  final ClubService service;

  @override
  State<ClubEditScreen> createState() => _ClubEditScreenState();
}

class _ClubEditScreenState extends State<ClubEditScreen> {
  final _form = GlobalKey<FormState>();
  late final _description = TextEditingController(
    text: widget.club.description,
  );
  late final _contact = TextEditingController(text: widget.club.contact);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _contact.dispose();
    super.dispose();
  }

  String? _validate(String? value, int maxLength) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Bu alanı doldur.';
    if (text.length > maxLength) return 'En fazla $maxLength karakter yaz.';
    return null;
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await waitForWrite(
        context,
        widget.service.updateProfile(
          widget.club.id,
          description: _description.text,
          contact: _contact.text,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Topluluğu düzenle')),
    body: StudentPage(
      maxWidth: 620,
      title: widget.club.name,
      child: AppCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Açıklama',
                  controller: _description,
                  enabled: !_busy,
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => _validate(value, 1000),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'İletişim bilgisi',
                  controller: _contact,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.none,
                  validator: (value) => _validate(value, 200),
                ),
                if (_error case final error?) ...[
                  const SizedBox(height: 12),
                  Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                AppButton(
                  label: 'Kaydet',
                  onPressed: _busy ? null : _save,
                  loading: _busy,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
