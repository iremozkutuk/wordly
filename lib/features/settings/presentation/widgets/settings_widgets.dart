import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';

abstract final class SettingsPalette {
  static const ink = Color(0xFF0D082C);
  static const muted = Color(0xFF797094);
  static const violet = Color(0xFF7541D3);
}

class SettingsBackground extends StatelessWidget {
  const SettingsBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF0E6FF), Color(0xFFF9FCFF), Color(0xFFECE6FF)],
        stops: [0, .45, 1],
      ),
    ),
    child: CustomPaint(painter: const _SettingsWaves(), child: child),
  );
}

class _SettingsWaves extends CustomPainter {
  const _SettingsWaves({this.card = false, this.blue = false});
  final bool card, blue;
  @override
  void paint(Canvas canvas, Size size) {
    final wave = Path()
      ..moveTo(size.width * (card ? .6 : .56), size.height)
      ..cubicTo(
        size.width * (card ? .88 : .1),
        size.height * .65,
        size.width * .79,
        size.height * .2,
        size.width,
        size.height * (card ? .1 : .24),
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      wave,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF4ECFF).withValues(alpha: .3),
            (blue ? const Color(0xFFCCEFFF) : const Color(0xFFE2CFFD))
                .withValues(alpha: .48),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_SettingsWaves oldDelegate) =>
      oldDelegate.card != card || oldDelegate.blue != blue;
}

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });
  final String title, subtitle;
  @override
  Widget build(BuildContext context) {
    final accessible = MediaQuery.textScalerOf(context).scale(16) > 23;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 88),
      child: Stack(
        alignment: Alignment.centerLeft,
        clipBehavior: Clip.none,
        children: [
          if (!accessible)
            Positioned(
              right: -10,
              top: -7,
              child: Image.asset(
                'assets/images/settings_gear.png',
                width: 138,
                height: 116,
                excludeFromSemantics: true,
                fit: BoxFit.contain,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: accessible ? 0 : 112),
                  child: Text(
                    title,
                    style: TextStyle(
                      color: SettingsPalette.ink,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      fontFamily: AppTextStyles.pageTitle.fontFamily,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: SettingsPalette.muted,
                    fontSize: 15,
                    height: 1.4,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSurface extends StatelessWidget {
  const _SettingsSurface({required this.child, this.blue = false, this.onTap});
  final Widget child;
  final bool blue;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 1.5),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: .94),
          const Color(0xFFF9F7FF).withValues(alpha: .78),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFA88DE0).withValues(alpha: .09),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          painter: _SettingsWaves(card: true, blue: blue),
          child: child,
        ),
      ),
    ),
  );
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon(this.icon, {this.blue = false});
  final IconData icon;
  final bool blue;
  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      gradient: LinearGradient(
        colors: blue
            ? [const Color(0xFFE0E7FF), const Color(0xFFE8EDFF)]
            : [const Color(0xFFF0E3FF), const Color(0xFFF5ECFF)],
      ),
    ),
    child: Icon(
      icon,
      color: blue ? const Color(0xFF6650FF) : SettingsPalette.violet,
      size: 27,
    ),
  );
}

class SettingsFieldCard extends StatelessWidget {
  const SettingsFieldCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.blue = false,
  });
  final IconData icon;
  final String label, value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  final bool blue;
  @override
  Widget build(BuildContext context) => _SettingsSurface(
    blue: blue,
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SettingIcon(icon, blue: blue),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: SettingsPalette.muted,
                    fontSize: 13,
                    height: 1.4,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      colors: blue
                          ? [const Color(0xFFEEF0FF), const Color(0xFFF1F0FC)]
                          : [const Color(0xFFF5ECFC), const Color(0xFFF8F2FF)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .85),
                    ),
                  ),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(value),
                    initialValue: value,
                    isExpanded: true,
                    dropdownColor: const Color(0xFFFBF8FF),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: SettingsPalette.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: SettingsPalette.violet,
                      size: 23,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                    ),
                    items: items,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class SettingsReminderCard extends StatelessWidget {
  const SettingsReminderCard({
    super.key,
    required this.enabled,
    required this.title,
    required this.subtitle,
    required this.timeTitle,
    required this.time,
    required this.onChanged,
    required this.onTime,
  });
  final bool enabled;
  final String title, subtitle, timeTitle, time;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTime;
  @override
  Widget build(BuildContext context) => _SettingsSurface(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingIcon(Icons.notifications_none_rounded),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: SettingsPalette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: SettingsPalette.muted,
                        fontSize: 12,
                        height: 1.4,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Semantics(
                label: title,
                child: Switch.adaptive(
                  key: const ValueKey('settings-notifications'),
                  value: enabled,
                  activeTrackColor: const Color(0xFF8A50FF),
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE3F2FF),
                  Color(0xFFF9F0FF),
                  Color(0xFFEEDFFF),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white.withValues(alpha: .3),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .7),
                      ),
                    ),
                    child: const Icon(
                      Icons.schedule_rounded,
                      color: Color(0xFF4F4289),
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      timeTitle,
                      style: TextStyle(
                        color: SettingsPalette.ink,
                        fontSize: 15,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: const ValueKey('settings-time'),
                    onPressed: onTime,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: .4),
                      foregroundColor: const Color(0xFF9143ED),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: .7),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 11,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time,
                          style:  TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class SettingsGuideCard extends StatelessWidget {
  const SettingsGuideCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _SettingsSurface(
    blue: true,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          const _SettingIcon(Icons.widgets_outlined, blue: true),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: SettingsPalette.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: SettingsPalette.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .6),
              border: Border.all(color: Colors.white),
            ),
            child: const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF50338D),
              size: 26,
            ),
          ),
        ],
      ),
    ),
  );
}
