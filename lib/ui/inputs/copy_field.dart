import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../branding/tokens/brand.dart';

/// Read-only value that copies to the clipboard on tap (SM-DP+, activation code).
class CopyField extends StatelessWidget {
  const CopyField({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: Brand.inkSoft, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Material(
          color: Brand.paper,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label copied')));
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(value, style: const TextStyle(fontFamily: 'Courier', fontSize: 14)),
                  ),
                  const Icon(Icons.copy_rounded, size: 18, color: Brand.primary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
