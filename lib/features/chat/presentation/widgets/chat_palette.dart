import 'package:flutter/material.dart';

abstract final class ChatPalette {
  static bool dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color ink(BuildContext context) =>
      dark(context) ? const Color(0xFFF4F0FF) : const Color(0xFF201B39);

  static Color muted(BuildContext context) =>
      dark(context) ? const Color(0xFFB1A7CC) : const Color(0xFF9289A9);

  static Color card(BuildContext context) => dark(context)
      ? const Color(0xFF302A43)
      : Colors.white.withValues(alpha: .88);
}
