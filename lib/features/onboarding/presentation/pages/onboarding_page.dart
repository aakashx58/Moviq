import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/moviq_logo.dart';
import '../../../auth/presentation/widgets/social_auth_buttons.dart';

/// First screen — clean, dark and brand-led (mirrors the UI reference).
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  void _go(BuildContext context, String route) {
    context.push(route);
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
            top: context.h(-150),
            left: context.w(-60),
            right: context.w(-60),
            child: IgnorePointer(
              child: Container(
                height: context.h(460),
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
              padding: EdgeInsets.fromLTRB(
                context.w(24),
                context.h(8),
                context.w(24),
                context.h(20),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          MoviqWordmark(), Spacer(), _LanguagePill(),
                        ],
                      ),
                      SizedBox(height: context.h(36)),
                      const _Entrance(
                        delay: 0,
                        child: Center(
                          child: MoviqLogo(size: 216, radius: 50, showGlow: true),
                        ),
                      ),
                      SizedBox(height: context.h(40)),
                      _Entrance(
                        delay: 0.15,
                        child: Column(
                          children: [
                            Text(
                              'A Simpler Way To\nGet Things Moving',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: context.sp(30),
                                fontWeight: AppFontWeights.bold,
                                height: 1.16,
                                letterSpacing: -1.1,
                                color: c.textPrimary,
                              ),
                            ),
                            SizedBox(height: context.h(14)),
                            Text(
                              'Discover services, order products and move anything with ease.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: context.sp(14),
                                fontWeight: AppFontWeights.medium,
                                height: 1.55,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: context.h(40)),
                      _Entrance(
                        delay: 0.3,
                        child: Column(
                          children: [
                            BrandButton(
                              label: 'Create Account',
                              variant: BrandButtonVariant.light,
                              onPressed: () => _go(context, Routes.register),
                            ),
                            SizedBox(height: context.h(12)),
                            BrandButton(
                              label: 'Log In',
                              variant: BrandButtonVariant.surface,
                              onPressed: () => _go(context, Routes.login),
                            ),
                            SizedBox(height: context.h(24)),
                            const SocialAuthButtons(),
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
      padding: EdgeInsets.symmetric(
        horizontal: context.w(12),
        vertical: context.h(9),
      ),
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
              fontSize: context.sp(11.5),
              fontWeight: AppFontWeights.bold,
              letterSpacing: 0.6,
              color: c.textPrimary,
            ),
          ),
          SizedBox(width: context.w(6)),
          Icon(AppIcons.public, size: context.sp(14), color: c.textSecondary),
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
            offset: Offset(0, context.h(22) * (1 - _animation.value)),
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
    AppIcons.inventory2Outline,
    AppIcons.localShippingOutline,
    AppIcons.locationOnOutline,
    AppIcons.shoppingBagOutline,
    AppIcons.routeOutline,
    AppIcons.allInbox,
    AppIcons.twoWheelerOutline,
    AppIcons.warehouseOutline,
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
