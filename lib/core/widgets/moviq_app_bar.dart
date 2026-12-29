import 'package:material_ui/material_ui.dart';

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
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: title == null ? null : Text(title!),
      leadingWidth: showBack ? 68 : 0,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: MoviqIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  tooltip: 'Back',
                  size: 42,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            )
          : null,
      actions: [
        ...actions,
        if (actions.isNotEmpty) const SizedBox(width: 16),
      ],
    );
  }
}
