import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';

class ParticipationFormScreen extends StatefulWidget {
  const ParticipationFormScreen({required this.event, super.key});

  final CampusEvent event;

  @override
  State<ParticipationFormScreen> createState() =>
      _ParticipationFormScreenState();
}

class _ParticipationFormScreenState extends State<ParticipationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  void _validate() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Örnek katılım formu')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.event.title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Bu önizlemede bilgiler gönderilmez.'),
                        const SizedBox(height: 24),
                        AppTextField(
                          label: 'Ad soyad',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Ad soyad alanını doldur.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        AppButton(label: 'Formu doğrula', onPressed: _validate),
                        const SizedBox(height: 8),
                        AppButton(
                          label: 'Vazgeç',
                          onPressed: () => Navigator.of(context).pop(),
                          outlined: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
