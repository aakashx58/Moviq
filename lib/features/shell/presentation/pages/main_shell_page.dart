import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../chats/presentation/pages/chats_page.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../shipments/presentation/pages/orders_page.dart';
import '../cubit/shell_cubit.dart';
import '../widgets/moviq_nav_bar.dart';

/// Signed-in home with bottom navigation: Home · Explore · Orders · Chats.
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ShellCubit>(
      create: (_) => ShellCubit(),
      child: const _ShellView(),
    );
  }
}

class _ShellView extends StatelessWidget {
  const _ShellView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShellCubit, int>(
      builder: (context, index) {
        final shell = context.read<ShellCubit>();
        return Scaffold(
          body: IndexedStack(
            index: index,
            children: const [
              HomePage(),
              ExplorePage(),
              OrdersPage(),
              ChatsPage(),
            ],
          ),
          bottomNavigationBar: MoviqNavBar(index: index, onTap: shell.select),
        );
      },
    );
  }
}
