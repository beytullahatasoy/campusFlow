import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// CampusFlow logosu: lacivert kare içinde altın renkli kep simgesi.
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 40, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppTheme.navy,
          borderRadius: BorderRadius.circular(size * .3),
        ),
        child: Icon(
          Icons.school_outlined,
          color: AppTheme.gold,
          size: size * .56,
        ),
      ),
    );
  }
}
