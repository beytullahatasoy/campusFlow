import 'package:flutter/material.dart';

import '../theme/category_style.dart';

// Etkinlik görseli. Yöneticinin verdiği bağlantı varsa o gösterilir; bağlantı
// yoksa, yüklenirken veya yüklenemezse kategori fotoğrafı kullanılır. O da yoksa
// kategori renginde bir geçiş ve simge gösterilir.
class EventArtwork extends StatelessWidget {
  const EventArtwork(
    this.category, {
    this.imageUrl,
    this.height = 92,
    this.width,
    super.key,
  });

  final String category;
  final String? imageUrl;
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
    final photo = Image.asset(
      'assets/images/categories/$category.jpg',
      fit: BoxFit.cover,
      width: double.infinity,
      height: height,
      errorBuilder: (_, _, _) => fallback,
    );
    final url = imageUrl;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: width ?? double.infinity,
        child: ClipRect(
          child: url == null
              ? photo
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: height,
                  // İlk kare gelene kadar varsayılan görsel durur.
                  frameBuilder: (_, child, frame, _) =>
                      frame == null ? photo : child,
                  errorBuilder: (_, _, _) => photo,
                ),
        ),
      ),
    );
  }
}
