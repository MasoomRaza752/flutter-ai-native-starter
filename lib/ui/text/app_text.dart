import 'package:flutter/material.dart';

/// The only text widget features use. Same API as [Text], so the whole app's
/// typography can change from one place.
class AppText extends StatelessWidget {
  const AppText(String this.data, {super.key, this.style, this.textAlign, this.maxLines, this.overflow, this.softWrap})
    : span = null;

  /// Mixed styles in one paragraph, like [Text.rich].
  const AppText.rich(InlineSpan this.span, {super.key, this.style, this.textAlign, this.maxLines, this.overflow, this.softWrap})
    : data = null;

  final String? data;
  final InlineSpan? span;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    final s = span;
    if (s != null) {
      return Text.rich(s, style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow, softWrap: softWrap);
    }
    return Text(data!, style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow, softWrap: softWrap);
  }
}
