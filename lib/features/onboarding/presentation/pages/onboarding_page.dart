import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/moviq_logo.dart';

/// First screen — clean, dark and brand-led (mirrors the UI reference).
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  void _go(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _CargoPattern(color: c.textPrimary),
          ),
          Positioned(
            top: -150,
            left: -60,
            right: -60,
            child: IgnorePointer(
              child: Container(
                height: 460,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.brand.withValues(alpha: 0.22),
                      AppColors.brand.withValues(alpha: 0),
                    ],
                    radius: 0.75,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const MoviqWordmark(),
                          const Spacer(),
                          const _LanguagePill(),
                        ],
                      ),
                      const SizedBox(height: 36),
                      const _Entrance(
                        delay: 0,
                        child: Center(
                          child: MoviqLogo(size: 216, radius: 50, showGlow: true),
                        ),
                      ),
                      const SizedBox(height: 40),
                      _Entrance(
                        delay: 0.15,
                        child: Column(
                          children: [
                            Text(
                              'A Simpler Way To\nGet Things Moving',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                height: 1.16,
                                letterSpacing: -1.1,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Discover services, order products and move anything with ease.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                height: 1.55,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      _Entrance(
                        delay: 0.3,
                        child: Column(
                          children: [
                            BrandButton(
                              label: 'Create Account',
                              variant: BrandButtonVariant.light,
                              onPressed: () => _go(context, Routes.register),
                            ),
                            const SizedBox(height: 12),
                            BrandButton(
                              label: 'Connect Account',
                              variant: BrandButtonVariant.surface,
                              onPressed: () => _go(context, Routes.login),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'I already have an account?',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: c.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _go(context, Routes.login),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 2,
                                    ),
                                    child: Text(
                                      'Login',
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: c.brand,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'EN',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.public_rounded, size: 14, color: c.textSecondary),
        ],
      ),
    );
  }
}

/// Fade + slide entrance driven by an [AnimationController] (no timers).
class _Entrance extends StatefulWidget {
  const _Entrance({required this.child, this.delay = 0});

  final Widget child;

  /// Fraction of the total duration to wait before animating (0–1).
  final double delay;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(widget.delay, 1, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - _animation.value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Subtle grid of logistics icons drifting behind the onboarding content.
class _CargoPattern extends StatelessWidget {
  const _CargoPattern({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CargoPatternPainter(color: color));
  }
}

class _CargoPatternPainter extends CustomPainter {
  _CargoPatternPainter({required this.color});

  final Color color;

  static const List<IconData> _icons = [
    Icons.inventory_2_outlined,
    Icons.local_shipping_outlined,
    Icons.location_on_outlined,
    Icons.shopping_bag_outlined,
    Icons.route_outlined,
    Icons.all_inbox_outlined,
    Icons.two_wheeler_outlined,
    Icons.warehouse_outlined,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 66.0;
    final paintColor = color.withValues(alpha: 0.045);
    var index = 0;

    for (double y = -12; y < size.height + cell; y += cell) {
      for (double x = -12; x < size.width + cell; x += cell) {
        final icon = _icons[index % _icons.length];
        final dx = x + ((index.isEven) ? 10 : 30);
        final dy = y + ((index % 3 == 0) ? 8 : 22);

        final painter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: 26,
              color: paintColor,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        canvas.save();
        canvas.translate(dx, dy);
        canvas.rotate(((index % 5) - 2) * 0.14);
        painter.paint(canvas, Offset.zero);
        canvas.restore();

        index++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CargoPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
