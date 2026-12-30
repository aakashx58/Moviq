import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'moviq_icon_button.dart';

/// Minimal top bar with the Moviq rounded-square back button.
class MoviqAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MoviqAppBar({
    super.key,
    this.title,
    this.actions = const [],
    this.showBack = true,
  });

  final String? title;
  final List<Widget> actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.commonTransparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: title == null ? null : Text(title!),
      leadingWidth: showBack ? context.w(68) : 0,
      leading: showBack
          ? Padding(
              padding: EdgeInsets.only(left: context.w(16)),
              child: Center(
                child: MoviqIconButton(
                  icon: AppIcons.arrowBack,
                  tooltip: 'Back',
                  size: context.w(42),
                  onTap: () {
                    if (context.canPop()) context.pop();
                  },
                ),
              ),
            )
          : null,
      actions: [
        ...actions,
        if (actions.isNotEmpty) SizedBox(width: context.w(16)),
      ],
    );
  }
}
