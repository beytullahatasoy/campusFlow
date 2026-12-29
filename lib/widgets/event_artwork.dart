import 'package:flutter/material.dart';

import '../theme/category_style.dart';

// Etkinlik görseli. assets/images/categories/<kategori>.jpg varsa fotoğraf,
// yoksa kategori renginde bir geçiş ve simge gösterilir.
class EventArtwork extends StatelessWidget {
  const EventArtwork(this.category, {this.height = 92, this.width, super.key});

  final String category;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(category);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.ink, style.accent],
        ),
      ),
      child: Stack(
        children: [
          // Köşeden taşan soluk büyük simge, düz rengi kırar.
          Positioned(
            right: -height * .12,
            bottom: -height * .22,
            child: Icon(
              style.icon,
              color: const Color(0x26FFFFFF),
              size: height * .95,
            ),
          ),
          Center(
            child: Icon(style.icon, color: Colors.white, size: height * .38),
          ),
        ],
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: width ?? double.infinity,
        child: ClipRect(
          child: Image.asset(
            'assets/images/categories/$category.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          ),
        ),
      ),
    );
  }
}
