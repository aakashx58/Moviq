import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// UI-only Google / Apple sign-in buttons for login and onboarding screens.
///
/// Wire [onGooglePressed] and [onApplePressed] to real auth providers later.
class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({
    super.key,
    this.onGooglePressed,
    this.onApplePressed,
    this.dividerLabel = 'or continue with',
  });

  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;
  final String dividerLabel;

  void _defaultPressed(BuildContext context, String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$provider sign-in is coming soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonBackground = isDark ? c.surface : Colors.white;
    final buttonForeground = isDark ? c.textPrimary : const Color(0xFF141416);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: c.outline, thickness: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                dividerLabel,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: c.textMuted,
                ),
              ),
            ),
            Expanded(child: Divider(color: c.outline, thickness: 1)),
          ],
        ),
        const SizedBox(height: 16),
        _SocialButton(
          label: 'Continue with Google',
          foreground: buttonForeground,
          background: buttonBackground,
          outline: c.outline,
          icon: const _GoogleIcon(),
          onPressed:
              onGooglePressed ??
              () => _defaultPressed(context, 'Google'),
        ),
        const SizedBox(height: 12),
        _SocialButton(
          label: 'Continue with Apple',
          foreground: buttonForeground,
          background: buttonBackground,
          outline: c.outline,
          icon: _AppleIcon(color: buttonForeground),
          onPressed:
              onApplePressed ??
              () => _defaultPressed(context, 'Apple'),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.foreground,
    required this.background,
    required this.outline,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color outline;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: outline),
            ),
            child: Row(
              children: [
                SizedBox(width: 24, height: 24, child: icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                      color: foreground,
                    ),
                  ),
                ),
                const SizedBox(width: 38),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four-colour Google "G" mark drawn directly on canvas (no image assets).
class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GoogleIconPainter());
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final stroke = r * 0.34;
    final rect = Rect.fromCircle(center: center, radius: r - stroke / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Blue — upper-right arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, 3 * math.pi / 2, math.pi / 2, false, paint);

    // Red — upper-left arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, math.pi, math.pi / 2, false, paint);

    // Yellow — lower-left arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi / 2, math.pi / 2, false, paint);

    // Green — lower-right arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0, math.pi / 2, false, paint);

    // Blue horizontal crossbar
    paint.color = const Color(0xFF4285F4);
    canvas.drawLine(center, Offset(size.width, center.dy), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Simple Apple silhouette drawn with paths (no image assets).
class _AppleIcon extends StatelessWidget {
  const _AppleIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _AppleIconPainter(color));
  }
}

class _AppleIconPainter extends CustomPainter {
  _AppleIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;

    // Leaf
    final leaf = Path()
      ..moveTo(w * 0.52, h * 0.26)
      ..cubicTo(
        w * 0.54,
        h * 0.08,
        w * 0.72,
        h * 0.02,
        w * 0.82,
        h * 0.06,
      )
      ..cubicTo(
        w * 0.8,
        h * 0.22,
        w * 0.66,
        h * 0.3,
        w * 0.52,
        h * 0.26,
      )
      ..close();
    canvas.drawPath(leaf, paint);

    // Apple body with a bite on the right
    final body = Path()
      ..moveTo(w * 0.52, h * 0.34)
      ..cubicTo(w * 0.4, h * 0.24, w * 0.2, h * 0.28, w * 0.12, h * 0.48)
      ..cubicTo(w * 0.04, h * 0.68, w * 0.16, h * 0.96, w * 0.3, h * 0.98)
      ..cubicTo(w * 0.38, h * 0.99, w * 0.42, h * 0.95, w * 0.5, h * 0.95)
      ..cubicTo(w * 0.58, h * 0.95, w * 0.62, h * 0.99, w * 0.7, h * 0.98)
      ..cubicTo(w * 0.84, h * 0.96, w * 0.96, h * 0.76, w * 0.96, h * 0.68)
      // Concave bite on the right edge
      ..cubicTo(w * 0.84, h * 0.7, w * 0.8, h * 0.56, w * 0.9, h * 0.46)
      ..cubicTo(w * 0.94, h * 0.42, w * 0.92, h * 0.34, w * 0.88, h * 0.34)
      ..cubicTo(w * 0.78, h * 0.28, w * 0.68, h * 0.3, w * 0.62, h * 0.32)
      ..cubicTo(w * 0.58, h * 0.33, w * 0.55, h * 0.34, w * 0.52, h * 0.34)
      ..close();
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(covariant _AppleIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
