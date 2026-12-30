import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/routing/app_router.dart' as router;
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/utils/responsive.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/shipments/presentation/cubit/shipment_cubit.dart';

/// Root widget — wires Cubits (flutter_bloc) and the theme into [MaterialApp].
class MoviqApp extends StatelessWidget {
  const MoviqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<ShipmentCubit>.value(value: sl<ShipmentCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return ScreenUtilInit(
            designSize: const Size(Responsive.designWidth, Responsive.designHeight),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, child) => MaterialApp.router(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              routerConfig: router.appRouter,
            ),
          );
        },
      ),
    );
  }
}
