import 'package:flutter/material.dart';

import '../../branding/tokens/brand.dart';

/// Small rounded label with an optional leading icon.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = Brand.tint, this.textColor = Brand.primaryDark, this.icon});
  final String text;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 14, color: textColor), const SizedBox(width: 4)],
      Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: textColor)),
    ]),
  );
}

/// Done / open state as a coloured [Pill].
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.done});
  final bool done;

  @override
  Widget build(BuildContext context) => done
      ? const Pill('Done', icon: Icons.check_rounded, color: Color(0xFFDCFCE7), textColor: Brand.success)
      : const Pill('Open', icon: Icons.radio_button_unchecked_rounded);
}
