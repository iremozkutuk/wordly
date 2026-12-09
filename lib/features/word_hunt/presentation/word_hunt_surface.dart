import 'package:flutter/material.dart';

const huntInk = Color(0xFF21194D);
const huntPurple = Color(0xFF7943FF);
const huntMuted = Color(0xFF9083C5);
const huntBackground = Color(0xFFF8F6FF);

class WordHuntSurface extends StatelessWidget {
  const WordHuntSurface({
    super.key,
    required this.turkish,
    required this.body,
    required this.pageKey,
  });
  final bool turkish;
  final Widget body;
  final Key pageKey;
  @override
  Widget build(BuildContext context) => Scaffold(
    key: pageKey,
    backgroundColor: huntBackground,
    appBar: AppBar(
      backgroundColor: huntBackground,
      surfaceTintColor: Colors.transparent,
      foregroundColor: huntInk,
      centerTitle: true,
      leading: IconButton(
        key: const ValueKey('close-word-hunt'),
        tooltip: turkish ? 'Geri' : 'Back',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.chevron_left_rounded, size: 29),
      ),
      title: Text(
        turkish ? 'Kelime Avı' : 'Word Hunt',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: body,
        ),
      ),
    ),
  );
}

class HuntButton extends StatelessWidget {
  const HuntButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(30),
      gradient: LinearGradient(
        colors: onPressed == null
            ? const [Color(0xFFD9CEF9), Color(0xFFCABBEE)]
            : const [Color(0xFF944EFF), Color(0xFF673AFF)],
      ),
    ),
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        disabledBackgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        minimumSize: const Size.fromHeight(58),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.arrow_forward_rounded, size: 23),
        ],
      ),
    ),
  );
}
