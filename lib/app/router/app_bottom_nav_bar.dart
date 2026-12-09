import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../features/learning/domain/learning_state.dart';
import '../theme/app_colors.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.learning,
    required this.onChatPressed,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final LearningState learning;
  final VoidCallback onChatPressed;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: currentIndex == 4
              ? Colors.transparent
              : HomePalette.lilac,
          indicatorShape: const StadiumBorder(),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? HomePalette.white
                  : HomePalette.cardTop,
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
                  fontFamily: AppTextStyles.pageTitle.fontFamily,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? HomePalette.ink
                  : HomePalette.cardTop,
              size: 25,
            ),
          ),
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    HomePalette.deepPurple,
                    HomePalette.navy,
                    HomePalette.deepPurple,
                  ],
                ),
                border: Border(
                  top: BorderSide(
                    color: HomePalette.lilac.withValues(alpha: .6),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: HomePalette.violet.withValues(alpha: .18),
                    blurRadius: 25,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: NavigationBar(
                height: 64,
                selectedIndex: currentIndex == 4
                    ? 2
                    : currentIndex < 2
                    ? currentIndex
                    : currentIndex + 1,
                onDestinationSelected: (index) {
                  if (index == 2) {
                    onChatPressed();
                  } else {
                    onDestinationSelected(index < 2 ? index : index - 1);
                  }
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home_rounded),
                    label: learning.text('Bugün', 'Today'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.menu_book_outlined),
                    selectedIcon: const Icon(Icons.menu_book_rounded),
                    label: learning.text('Kelimeler', 'Words'),
                  ),
                  const NavigationDestination(
                    icon: SizedBox(width: 25, height: 25),
                    label: '',
                    enabled: false,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.bolt_outlined),
                    selectedIcon: const Icon(Icons.bolt_rounded),
                    label: learning.text('İlerleme', 'Progress'),
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.grid_view_outlined),
                    selectedIcon: const Icon(Icons.grid_view_rounded),
                    label: learning.text('Ayarlar', 'Settings'),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: _ChatButton(
                label: learning.text('Sohbet', 'Chat'),
                onPressed: onChatPressed,
                selected: currentIndex == 4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatButton extends StatefulWidget {
  const _ChatButton({
    required this.label,
    required this.onPressed,
    required this.selected,
  });
  final String label;
  final VoidCallback onPressed;
  final bool selected;

  @override
  State<_ChatButton> createState() => _ChatButtonState();
}

class _ChatButtonState extends State<_ChatButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();
  }

  late final Animation<double> _pulse = TweenSequence<double>([
    for (var i = 0; i < 3; i++) ...[
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.07,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.07,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1,
      ),
    ],
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: MediaQuery.disableAnimationsOf(context)
              ? const AlwaysStoppedAnimation(1.0)
              : _pulse,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF5271FF), Color(0xFF7251F4)],
              ),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: widget.selected ? .95 : .65,
                ),
                width: widget.selected ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7251F4).withValues(alpha: .35),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: IconButton(
              key: const ValueKey('open-chat'),
              tooltip: widget.label,
              onPressed: widget.onPressed,
              iconSize: 48,
              padding: const EdgeInsets.all(6),
              icon: const CustomPaint(
                size: Size(48, 48),
                painter: _RobotIconPainter(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          widget.label,
          style: const TextStyle(
            color: HomePalette.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RobotIconPainter extends CustomPainter {
  const _RobotIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final white = Paint()..color = Colors.white;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // A small antenna, soft ear pieces and a rounded helmet like the reference.
    canvas.drawLine(const Offset(32, 11), const Offset(32, 15), stroke);
    canvas.drawOval(const Rect.fromLTWH(29, 4, 6, 8), white);
    for (final x in [4.0, 55.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 29, 5, 17),
          const Radius.circular(3),
        ),
        white,
      );
    }
    final helmet = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(11, 17, 42, 40),
          const Radius.circular(19),
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 25, 28, 23),
          const Radius.circular(10),
        ),
      );
    canvas.drawPath(helmet, white);
    canvas.drawCircle(const Offset(25, 35), 2.5, white);
    canvas.drawCircle(const Offset(39, 35), 2.5, white);
    final smile = Path()
      ..moveTo(29, 42)
      ..quadraticBezierTo(32, 44, 35, 42);
    canvas.drawPath(smile, stroke..strokeWidth = 2.5);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RobotIconPainter oldDelegate) => false;
}
