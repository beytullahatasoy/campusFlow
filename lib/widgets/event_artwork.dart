import 'package:flutter/material.dart';

import '../theme/category_style.dart';

// Etkinlik görseli yerine kategori rengi ve simgesi.
class EventArtwork extends StatelessWidget {
  const EventArtwork(this.category, {this.height = 92, super.key});

  final String category;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(category);
    return ExcludeSemantics(
      child: Container(
        height: height,
        color: style.background,
        alignment: Alignment.center,
        child: Icon(style.icon, color: style.ink, size: height * .42),
      ),
    );
  }
}
