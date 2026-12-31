import 'package:get_it/get_it.dart';

import '../../core/services/location_service.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/shipments/data/datasources/shipment_remote_data_source.dart';
import '../../features/shipments/data/repositories/shipment_repository_impl.dart';
import '../../features/shipments/domain/repositories/shipment_repository.dart';
import '../../features/shipments/domain/usecases/cancel_shipment_usecase.dart';
import '../../features/shipments/domain/usecases/create_shipment_usecase.dart';
import '../../features/shipments/domain/usecases/get_shipment_by_id_usecase.dart';
import '../../features/shipments/domain/usecases/get_shipments_usecase.dart';
import '../../features/shipments/presentation/cubit/shipment_cubit.dart';
import '../theme/theme_cubit.dart';

/// Global service locator (GetIt) — wired once from `main.dart`.
final GetIt sl = GetIt.instance;

/// Registers data sources, repositories, use cases and Cubits.
Future<void> configureDependencies() async {
  // ------------------------------------------------------------------ Location
  sl.registerLazySingleton<LocationService>(() => LocationService.instance);

  // ----------------------------------------------------------------- Theme
  sl.registerLazySingleton<ThemeCubit>(ThemeCubit.new);

  // ------------------------------------------------------------------ Auth
  sl.registerLazySingleton<AuthLocalDataSource>(AuthLocalDataSourceImpl.new);
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl<AuthLocalDataSource>()));
  sl.registerFactory(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerFactory(() => RegisterUseCase(sl<AuthRepository>()));
  sl.registerFactory(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerFactory(() => GetCurrentUserUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      sl<LoginUseCase>(),
      sl<RegisterUseCase>(),
      sl<LogoutUseCase>(),
      sl<GetCurrentUserUseCase>(),
      sl<LocationService>(),
    ),
  );

  // ------------------------------------------------------------- Shipments
  sl.registerLazySingleton<ShipmentRemoteDataSource>(ShipmentRemoteDataSourceImpl.new);
  sl.registerLazySingleton<ShipmentRepository>(
    () => ShipmentRepositoryImpl(sl<ShipmentRemoteDataSource>()),
  );
  sl.registerFactory(() => GetShipmentsUseCase(sl<ShipmentRepository>()));
  sl.registerFactory(() => GetShipmentByIdUseCase(sl<ShipmentRepository>()));
  sl.registerFactory(() => CreateShipmentUseCase(sl<ShipmentRepository>()));
  sl.registerFactory(() => CancelShipmentUseCase(sl<ShipmentRepository>()));
  sl.registerLazySingleton<ShipmentCubit>(
    () => ShipmentCubit(
      sl<GetShipmentsUseCase>(),
      sl<CreateShipmentUseCase>(),
      sl<CancelShipmentUseCase>(),
    ),
  );
}
