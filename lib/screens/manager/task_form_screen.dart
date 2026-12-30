import 'package:flutter/material.dart';

import '../../models/event_task.dart';
import '../../models/membership.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../utils/campus_format.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/student_page.dart';

// Görev oluşturma/düzenleme. Yalnız onaylı üyelere atama yapılabilir.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    required this.taskId,
    required this.eventId,
    required this.clubId,
    required this.members,
    required this.onSave,
    this.task,
    super.key,
  });

  final String taskId;
  final String eventId;
  final String clubId;
  final List<Membership> members;
  final EventTask? task;
  final Future<void> Function(EventTask task) onSave;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  // Üyeliği sonlanmış kişi listede olmadığı için atama boş başlar.
  late String? _assignedTo =
      widget.members.any((item) => item.userId == widget.task?.assignedTo)
      ? widget.task?.assignedTo
      : null;
  late DateTime? _dueAt = widget.task?.dueAt;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final today = campusDay(DateTime.now());
    final current = _dueAt == null ? today : campusDay(_dueAt!);
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: current.isBefore(today) ? current : today,
      lastDate: DateTime(today.year + 2, 12, 31),
    );
    if (date == null || !mounted) return;
    // Seçilen günün sonu (Türkiye saatiyle 23:59).
    setState(() {
      _dueAt = DateTime.utc(date.year, date.month, date.day, 20, 59);
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final dueAt = _dueAt;
    if (dueAt == null) {
      setState(() => _error = 'Son tarihi seç.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await waitForWrite(
        context,
        widget.onSave(
          EventTask(
            id: widget.taskId,
            eventId: widget.eventId,
            clubId: widget.clubId,
            title: _title.text.trim(),
            description: _description.text.trim(),
            dueAt: dueAt,
            assignedTo: _assignedTo,
            status: widget.task?.status ?? TaskStatus.todo,
            // Kişi değişmediyse atama zamanı korunur.
            assignedAt: _assignedTo == widget.task?.assignedTo
                ? widget.task?.assignedAt
                : null,
          ),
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
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Yeni görev' : 'Görevi düzenle'),
      ),
      body: StudentPage(
        maxWidth: 600,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Başlık',
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) =>
                    validateText(value, 'Başlık', min: 3, max: 120),
              ),
              gap,
              AppTextField(
                label: 'Açıklama (isteğe bağlı)',
                controller: _description,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) =>
                    validateOptionalText(value, 'Açıklama', max: 1000),
              ),
              gap,
              DropdownButtonFormField<String?>(
                initialValue: _assignedTo,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Atanan üye'),
                items: [
                  const DropdownMenuItem(child: Text('Atama yapma')),
                  for (final member in widget.members)
                    DropdownMenuItem(
                      value: member.userId,
                      child: Text(member.displayName),
                    ),
                ],
                onChanged: (value) => _assignedTo = value,
              ),
              gap,
              OutlinedButton.icon(
                onPressed: _busy ? null : _chooseDate,
                icon: const Icon(Icons.event, size: 18),
                label: Text(
                  _dueAt == null
                      ? 'Son tarih seç'
                      : 'Son tarih: ${campusDate(_dueAt!)}',
                ),
              ),
              if (_error case final message?) ...[
                gap,
                Text(message, style: const TextStyle(color: AppTheme.red)),
              ],
              gap,
              AppButton(label: 'Kaydet', loading: _busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
