import 'package:flutter/material.dart';

import '../../models/campus_event.dart';
import '../../theme/app_theme.dart';
import '../../utils/campus_date.dart';
import '../../utils/campus_format.dart';
import '../../utils/error_messages.dart';
import '../../utils/slow_write.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/student_page.dart';

// Etkinlik oluşturma ve düzenleme formu. event null ise yeni taslaktır.
class EventFormScreen extends StatefulWidget {
  const EventFormScreen({
    required this.clubId,
    required this.onSave,
    this.event,
    super.key,
  });

  final String clubId;
  final CampusEvent? event;
  final Future<void> Function(CampusEvent event) onSave;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.event?.title);
  late final _description = TextEditingController(
    text: widget.event?.description,
  );
  late final _venue = TextEditingController(text: widget.event?.venue);
  late final _speaker = TextEditingController(text: widget.event?.speaker);
  late final _image = TextEditingController(text: widget.event?.imageUrl);
  late var _category = widget.event?.category ?? EventCategory.technology.name;
  late var _type = widget.event?.type ?? EventType.physical;
  late var _outdoor = widget.event?.outdoor ?? false;
  late DateTime? _start = widget.event?.startsAt;
  late DateTime? _end = widget.event?.endsAt;
  bool _busy = false;
  String? _timeError;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_title, _description, _venue, _speaker, _image]) {
      controller.dispose();
    }
    super.dispose();
  }

  // Tarih ve saat seçilir; değer Türkiye saatinden (UTC+3) UTC'ye çevrilir.
  Future<DateTime?> _pickMoment(DateTime? current) async {
    final initial = campusTime(current ?? DateTime.now());
    final today = campusDay(DateTime.now());
    final day = DateTime(initial.year, initial.month, initial.day);
    final date = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: day.isBefore(today) ? day : today,
      lastDate: DateTime(today.year + 2, 12, 31),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    if (time == null) return null;
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour - 3,
      time.minute,
    );
  }

  Future<void> _chooseStart() async {
    final picked = await _pickMoment(_start);
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      // Bitiş boşsa iki saat sonrası önerilir.
      _end ??= picked.add(const Duration(hours: 2));
      _timeError = null;
    });
  }

  Future<void> _chooseEnd() async {
    final picked = await _pickMoment(_end ?? _start);
    if (picked == null || !mounted) return;
    setState(() {
      _end = picked;
      _timeError = null;
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    final valid = _formKey.currentState!.validate();
    final timeError = validateEventRange(_start, _end);
    setState(() => _timeError = timeError);
    if (!valid || timeError != null) return;

    String? optional(TextEditingController controller) {
      final text = controller.text.trim();
      return text.isEmpty ? null : text;
    }

    final old = widget.event;
    final event = CampusEvent(
      id: old?.id ?? '',
      clubId: widget.clubId,
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      startsAt: _start!,
      endsAt: _end!,
      type: _type,
      venue: _venue.text.trim(),
      outdoor: _type == EventType.physical && _outdoor,
      speaker: optional(_speaker),
      imageUrl: optional(_image),
      status: old?.status ?? EventStatus.draft,
      createdAt: old?.createdAt ?? DateTime.now(),
    );

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await waitForWrite(context, widget.onSave(event));
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _timeButton(String label, DateTime? value, VoidCallback onPressed) =>
      OutlinedButton.icon(
        onPressed: _busy ? null : onPressed,
        icon: const Icon(Icons.schedule, size: 18),
        label: Text(
          value == null ? '$label seç' : '$label: ${campusDateTime(value)}',
        ),
      );

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final online = _type == EventType.online;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.event == null ? 'Yeni etkinlik' : 'Etkinliği düzenle',
        ),
      ),
      body: StudentPage(
        maxWidth: 600,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Etkinlik adı',
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    validateText(value, 'Etkinlik adı', min: 3, max: 120),
              ),
              gap,
              AppTextField(
                label: 'Açıklama',
                controller: _description,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: (value) =>
                    validateText(value, 'Açıklama', max: 2000),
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
                onChanged: (value) => setState(() => _category = value!),
              ),
              gap,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _timeButton('Başlangıç', _start, _chooseStart),
                  _timeButton('Bitiş', _end, _chooseEnd),
                ],
              ),
              if (_timeError case final message?)
                Text(message, style: const TextStyle(color: AppTheme.red)),
              gap,
              Wrap(
                spacing: 8,
                children: [
                  for (final type in EventType.values)
                    ChoiceChip(
                      label: Text(type.label),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              gap,
              AppTextField(
                label: online ? 'Bağlantı' : 'Mekân',
                controller: _venue,
                textCapitalization: TextCapitalization.none,
                validator: (value) => online
                    ? validateLink(value)
                    : validateText(value, 'Mekân', max: 300),
              ),
              if (!online)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Açık havada'),
                  value: _outdoor,
                  onChanged: (value) => setState(() => _outdoor = value),
                ),
              gap,
              AppTextField(
                label: 'Konuşmacı (isteğe bağlı)',
                controller: _speaker,
                validator: (value) =>
                    validateOptionalText(value, 'Konuşmacı', max: 120),
              ),
              gap,
              AppTextField(
                label: 'Görsel bağlantısı (isteğe bağlı)',
                controller: _image,
                textCapitalization: TextCapitalization.none,
                keyboardType: TextInputType.url,
                validator: (value) => validateLink(value, required: false),
              ),
              if (_error case final message?) ...[
                gap,
                Text(message, style: const TextStyle(color: AppTheme.red)),
              ],
              gap,
              AppButton(
                label: widget.event == null ? 'Taslak olarak kaydet' : 'Kaydet',
                loading: _busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
