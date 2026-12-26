import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/campus_format.dart';

// Google hesabında fotoğraf varsa onu, yoksa adın baş harflerini gösterir.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.name,
    this.photoUrl,
    this.radius = 28,
    super.key,
  });

  final String name;
  final String? photoUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.mutedGold,
        // Fotoğraf yüklenemezse alttaki baş harfler görünür kalır.
        foregroundImage: url == null ? null : NetworkImage(url),
        onForegroundImageError: url == null ? null : (_, _) {},
        child: Text(
          initials(name),
          // Daire sabit boyutlu olduğu için yazı büyütmesi uygulanmaz.
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: radius * .7, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
