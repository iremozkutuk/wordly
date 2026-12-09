import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'cinematic_scene.dart';

/// A one-shot overlay: routing and data loading continue beneath the intro.
class WordlySplash extends StatefulWidget {
  const WordlySplash({super.key, required this.child});
  final Widget child;
  static const duration = Duration(milliseconds: 5800);

  @override
  State<WordlySplash> createState() => _WordlySplashState();
}

class _WordlySplashState extends State<WordlySplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: WordlySplash.duration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              setState(() => _visible = false);
            }
          });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _visible = false;
    } else if (!_started && _visible) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeFocus(
        excluding: _visible,
        child: ExcludeSemantics(
          excluding: _visible,
          child: TickerMode(
            enabled: !_visible,
            child: IgnorePointer(ignoring: _visible, child: widget.child),
          ),
        ),
      ),
      if (_visible)
        Positioned.fill(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: Semantics(
              key: const ValueKey('wordly-splash'),
              scopesRoute: true,
              explicitChildNodes: true,
              namesRoute: true,
              label: Localizations.localeOf(context).languageCode == 'tr'
                  ? 'Wordly açılıyor'
                  : 'Wordly is opening',
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _SplashScene(t: _controller.value),
              ),
            ),
          ),
        ),
    ],
  );
}

class _SplashScene extends StatelessWidget {
  const _SplashScene({required this.t});
  final double t;
  @override
  Widget build(BuildContext context) => CinematicScene(progress: t);
}
