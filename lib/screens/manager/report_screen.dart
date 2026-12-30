import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../models/event_report.dart';
import '../../services/report_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_format.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/live_data.dart';
import '../../widgets/student_page.dart';

// Tamamlanan etkinliğin raporunu yazma ve düzenleme.
class ReportScreen extends StatelessWidget {
  const ReportScreen({required this.event, required this.service, super.key});

  final CampusEvent event;
  final ReportService service;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Faaliyet raporu')),
    body: StudentPage(
      maxWidth: 700,
      title: event.title,
      child: LiveData<EventReport?>(
        open: () => service.watch(event.id),
        builder: (context, report) =>
            _ReportForm(event: event, report: report, service: service),
      ),
    ),
  );
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({
    required this.event,
    required this.report,
    required this.service,
  });

  final CampusEvent event;
  final EventReport? report;
  final ReportService service;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _formKey = GlobalKey<FormState>();
  late final _purpose = TextEditingController(text: widget.report?.purpose);
  late final _activities = TextEditingController(
    text: widget.report?.activities,
  );
  late final _outcomes = TextEditingController(text: widget.report?.outcomes);
  late final _evaluation = TextEditingController(
    text: widget.report?.evaluation,
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_purpose, _activities, _outcomes, _evaluation]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await waitForWrite(
        context,
        widget.service.save(
          EventReport(
            eventId: widget.event.id,
            clubId: widget.event.clubId,
            purpose: _purpose.text.trim(),
            activities: _activities.text.trim(),
            outcomes: _outcomes.text.trim(),
            evaluation: _evaluation.text.trim(),
          ),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Rapor kaydedildi.')));
      }
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String label, TextEditingController controller) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: AppTextField(
      label: label,
      controller: controller,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      validator: (value) => validateText(value, label, max: 2000),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final updatedAt = widget.report?.updatedAt;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            updatedAt == null
                ? 'Bu rapor topluluğun kendi kaydıdır; üniversiteye gönderilmez.'
                : 'Son güncelleme: ${campusDateTime(updatedAt)}',
            style: const TextStyle(color: AppTheme.muted),
          ),
          const SizedBox(height: 12),
          _field('Amaç', _purpose),
          _field('Yapılan çalışma', _activities),
          _field('Elde edilen çıktılar', _outcomes),
          _field('Değerlendirme', _evaluation),
          if (_error case final message?)
            Text(message, style: const TextStyle(color: AppTheme.red)),
          AppButton(label: 'Raporu kaydet', loading: _busy, onPressed: _save),
        ],
      ),
    );
  }
}
