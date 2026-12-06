import 'package:flutter/material.dart';

/// Primary action (dark pill). Styled by `filledButtonTheme` in the app theme.
class AppFilledButton extends StatelessWidget {
  const AppFilledButton({super.key, required this.onPressed, required this.child, this.style}) : icon = null, label = null;

  const AppFilledButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required Widget this.label,
    this.style,
  }) : child = null;

  final VoidCallback? onPressed;
  final Widget? child;
  final Widget? icon;
  final Widget? label;
  final ButtonStyle? style;

  static ButtonStyle styleFrom({Color? backgroundColor, Color? foregroundColor, Size? minimumSize}) =>
      FilledButton.styleFrom(backgroundColor: backgroundColor, foregroundColor: foregroundColor, minimumSize: minimumSize);

  @override
  Widget build(BuildContext context) => icon != null
      ? FilledButton.icon(onPressed: onPressed, icon: icon, label: label!, style: style)
      : FilledButton(onPressed: onPressed, style: style, child: child);
}

/// Secondary action (outlined pill). Styled by `outlinedButtonTheme`.
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({super.key, required this.onPressed, required this.child, this.style}) : icon = null, label = null;

  const AppOutlinedButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required Widget this.label,
    this.style,
  }) : child = null;

  final VoidCallback? onPressed;
  final Widget? child;
  final Widget? icon;
  final Widget? label;
  final ButtonStyle? style;

  static ButtonStyle styleFrom({Color? foregroundColor, BorderSide? side, Size? minimumSize}) =>
      OutlinedButton.styleFrom(foregroundColor: foregroundColor, side: side, minimumSize: minimumSize);

  @override
  Widget build(BuildContext context) => icon != null
      ? OutlinedButton.icon(onPressed: onPressed, icon: icon, label: label!, style: style)
      : OutlinedButton(onPressed: onPressed, style: style, child: child);
}

/// Low-emphasis action (links, dialog actions).
class AppTextButton extends StatelessWidget {
  const AppTextButton({super.key, required this.onPressed, required this.child, this.style});

  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;

  static ButtonStyle styleFrom({Color? foregroundColor}) => TextButton.styleFrom(foregroundColor: foregroundColor);

  @override
  Widget build(BuildContext context) => TextButton(onPressed: onPressed, style: style, child: child);
}
