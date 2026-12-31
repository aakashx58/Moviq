import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';

/// Floating pill bottom navigation — Home · Explore · Orders · Chats.
class MoviqNavBar extends StatelessWidget {
  const MoviqNavBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(context.w(12), 0, context.w(12), context.h(12)),
        child: Container(
          height: context.h(70),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppColors.commonBlack.withValues(alpha: isDark ? 0.4 : 0.08),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
              side: BorderSide(color: c.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(8)),
              child: Row(
                children: [
                  _NavItem(
                    activeIcon: AppIcons.home,
                    icon: AppIcons.homeOutline,
                    label: 'Home',
                    active: index == 0,
                    onTap: () => onTap(0),
                  ),
                  _NavItem(
                    activeIcon: AppIcons.explore,
                    icon: AppIcons.exploreOutline,
                    label: 'Explore',
                    active: index == 1,
                    onTap: () => onTap(1),
                  ),
                  _NavItem(
                    activeIcon: AppIcons.receiptLong,
                    icon: AppIcons.receiptLongOutline,
                    label: 'Orders',
                    active: index == 2,
                    onTap: () => onTap(2),
                  ),
                  _NavItem(
                    activeIcon: AppIcons.chatBubble,
                    icon: AppIcons.chatBubbleOutline,
                    label: 'Chats',
                    active: index == 3,
                    onTap: () => onTap(3),
                  ),
                  _NavItem(
                    activeIcon: AppIcons.profile,
                    icon: AppIcons.person,
                    label: 'Profile',
                    active: index == 4,
                    onTap: () => onTap(4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.activeIcon,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData activeIcon;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: context.w(50),
                height: context.h(30),
                decoration: BoxDecoration(
                  color: active ? c.surfaceHigh : AppColors.commonTransparent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  active ? activeIcon : icon,
                  size: context.sp(21),
                  color: active ? c.textPrimary : c.textMuted,
                ),
              ),
              SizedBox(height: context.h(4)),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(10.5),
                  fontWeight: active ? AppFontWeights.semiBold : AppFontWeights.medium,
                  color: active ? c.textPrimary : c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
