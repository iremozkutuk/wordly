import 'package:flutter/material.dart';

/// Source rectangles refer to the original 1536 × 1024 robot sprite sheet.
/// Render a single pose directly, preserving the supplied image unchanged.
enum RobotPose { normal, greeting, thinking, portrait, listening }

class RobotAvatar extends StatelessWidget {
  const RobotAvatar({
    super.key,
    this.pose = RobotPose.normal,
    this.width = 48,
    this.height = 72,
  });

  final RobotPose pose;
  final double width, height;

  @override
  Widget build(BuildContext context) {
    final frame = switch (pose) {
      RobotPose.portrait => const Rect.fromLTWH(15, 35, 139, 143),
      RobotPose.normal => const Rect.fromLTWH(17, 37, 132, 201),
      RobotPose.greeting => const Rect.fromLTWH(642, 18, 176, 220),
      RobotPose.thinking => const Rect.fromLTWH(1191, 474, 139, 168),
      RobotPose.listening => const Rect.fromLTWH(1192, 175, 146, 130),
    };
    return Semantics(
      image: true,
      label: 'Wordly',
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            pose == RobotPose.portrait ? width / 2 : 14,
          ),
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: frame.width,
              height: frame.height,
              child: ClipRect(
                child: Stack(
                  children: [
                    Positioned(
                      left: -frame.left,
                      top: -frame.top,
                      width: 1536,
                      height: 1024,
                      child: Image.asset(
                        'assets/images/robot.png',
                        width: 1536,
                        height: 1024,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
