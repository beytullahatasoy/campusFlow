import 'package:flutter/material.dart';

import '../../models/club.dart';
import '../../models/user_profile.dart';
import '../../utils/error_messages.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_page.dart';

// Kayıtta isteğe bağlı seçimler. İkisi de yetki vermez: üyeliği topluluk
// başkanı, başkanlığı sistem yöneticisi onaylar.
typedef SignupChoices = ({Set<String> clubIds, bool president});

// Hem ilk girişte profil tamamlama hem de profil düzenleme için kullanılır.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({
    required this.profile,
    required this.onSave,
    this.onSignOut,
    this.clubs,
    this.onChoices,
    super.key,
  });

  final UserProfile profile;
  final Future<void> Function(UserProfile profile) onSave;

  // Yalnızca profil tamamlama ekranında verilir.
  final VoidCallback? onSignOut;

  // Yalnız tamamlama ekranında: seçilebilecek topluluklar ve seçim bildirimi.
  final Stream<List<Club>>? clubs;
  final ValueChanged<SignupChoices>? onChoices;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.displayName);
  late final _department = TextEditingController(
    text: widget.profile.department,
  );
  late final _interests = TextEditingController(
    text: widget.profile.interests.join(', '),
  );
  late int? _year = UserProfile.years.contains(widget.profile.year)
      ? widget.profile.year
      : null;
  bool _busy = false;
  String? _error;
  bool _member = false;
  bool _president = false;
  final _clubIds = <String>{};

  bool get _isCompletion => widget.onSignOut != null;

  @override
  void dispose() {
    _name.dispose();
    _department.dispose();
    _interests.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    widget.onChoices?.call((
      clubIds: _member ? {..._clubIds} : <String>{},
      president: _president,
    ));
    try {
      await widget.onSave(
        UserProfile(
          uid: widget.profile.uid,
          email: widget.profile.email,
          displayName: _name.text.trim(),
          department: _department.text.trim(),
          year: _year!,
          interests: parseInterests(_interests.text),
          createdAt: widget.profile.createdAt,
        ),
      );
      // Tamamlama ekranını AuthGate kendiliğinden değiştirir.
      if (mounted && !_isCompletion) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profilin güncellendi.')));
        Navigator.of(context).pop();
      }
    } catch (error) {
      // Form dolu kalır; kullanıcı aynı düğmeyle tekrar deneyebilir.
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<Widget> _choices() => [
    const SizedBox(height: 8),
    CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: const Text('Topluluk üyesiyim'),
      subtitle: const Text('Başkan onaylayınca üye olursun.'),
      value: _member,
      onChanged: _busy ? null : (value) => setState(() => _member = value!),
    ),
    // StreamBuilder hep ağaçta kalır; böylece akış ikinci kez dinlenmez.
    StreamBuilder<List<Club>>(
      stream: widget.clubs,
      builder: (context, snapshot) {
        if (!_member) return const SizedBox.shrink();
        final clubs = snapshot.data ?? const <Club>[];
        if (clubs.isEmpty) {
          return const Text('Topluluklar henüz yüklenemedi.');
        }
        return Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final club in clubs)
              FilterChip(
                label: Text(club.name),
                selected: _clubIds.contains(club.id),
                onSelected: (on) => setState(
                  () => on ? _clubIds.add(club.id) : _clubIds.remove(club.id),
                ),
              ),
          ],
        );
      },
    ),
    CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: const Text('Topluluk başkanıyım'),
      subtitle: const Text('Kayıttan sonra başvuru formu açılır.'),
      value: _president,
      onChanged: _busy ? null : (value) => setState(() => _president = value!),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: _isCompletion ? 'Profilini tamamla' : 'Profili düzenle',
      description: '${widget.profile.email} · ${UserProfile.universityName}',
      showBrand: _isCompletion,
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Ad soyad',
                icon: Icons.person_outline,
                controller: _name,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                validator: validateFullName,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Bölüm',
                icon: Icons.school_outlined,
                controller: _department,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                validator: validateDepartment,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _year,
                // Dar ekranda ve büyük yazıda taşmaması için.
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Sınıf'),
                items: [
                  for (final year in UserProfile.years)
                    DropdownMenuItem(
                      value: year,
                      child: Text(UserProfile.yearName(year)),
                    ),
                ],
                onChanged: _busy ? null : (year) => _year = year,
                validator: (year) => year == null ? 'Sınıfını seç.' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'İlgi alanları (isteğe bağlı)',
                controller: _interests,
                enabled: !_busy,
                textCapitalization: TextCapitalization.sentences,
                helperText: 'Virgülle ayır: Mobil geliştirme, Voleybol',
                validator: validateInterests,
              ),
              if (widget.onChoices != null) ..._choices(),
              const SizedBox(height: 20),
              AppButton(label: 'Kaydet', loading: _busy, onPressed: _save),
              FormMessage(_error),
              if (_isCompletion) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy ? null : widget.onSignOut,
                  child: const Text('Çıkış yap'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
