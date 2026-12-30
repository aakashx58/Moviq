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

class _ShellView extends StatefulWidget {
  const _ShellView();

  static const List<Widget> _pages = [
    HomePage(),
    ExplorePage(),
    OrdersPage(),
    ChatsPage(),
  ];

  @override
  State<_ShellView> createState() => _ShellViewState();
}

class _ShellViewState extends State<_ShellView> {
  int _index = ShellCubit.home;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShellCubit, int>(
      listener: (context, index) {
        setState(() => _index = index.clamp(0, ShellCubit.tabCount - 1));
      },
      child: Scaffold(
        body: IndexedStack(
          key: ValueKey(_index),
          index: _index,
          children: _ShellView._pages,
        ),
        bottomNavigationBar: MoviqNavBar(
          index: _index,
          onTap: (i) => context.read<ShellCubit>().select(i),
        ),
      ),
    );
  }
}
