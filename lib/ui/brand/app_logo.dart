import 'package:flutter/material.dart';

import '../../branding/tokens/brand.dart';

/// The app wordmark. `light: true` on dark or gradient backgrounds.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.light = false, this.size = 22});
  final bool light;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : Brand.ink;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: size * 1.3,
        height: size * 1.3,
        decoration: BoxDecoration(color: Brand.accent, borderRadius: BorderRadius.circular(size * .35)),
        child: Icon(Icons.auto_awesome_rounded, size: size * .85, color: Brand.ink),
      ),
      SizedBox(width: size * .45),
      Text('starter', style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color, letterSpacing: -.5)),
    ]);
  }
}
