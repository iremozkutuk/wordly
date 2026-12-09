import 'package:flutter/material.dart';
import 'arrival_stage.dart';

class CinematicScene extends StatelessWidget {
  const CinematicScene({super.key, required this.progress});
  final double progress;
  static const assets = ArrivalStage.assets;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 1 - arrivalEase(progress, .88, 1),
    child: Material(
      color: const Color(0xFF0D082C),
      child: LoginBackdrop(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: arrivalEase(progress, .72, .88),
                      child: const LoginBrand(),
                    ),
                    ArrivalStage(progress: progress),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
