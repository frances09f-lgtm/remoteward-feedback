import 'package:get_it/get_it.dart';

import '../../data/local/app_database.dart';
import '../../data/local/feedback_dao.dart';
import '../../data/repositories/feedback_repository.dart';
import '../../features/auth/auth_bloc.dart';
import '../../features/auth/auth_repository.dart';
import '../../features/entries/entries_cubit.dart';
import '../../features/feedback/feedback_form_bloc.dart';
import '../services/biometric_service.dart';
import '../services/device_info_service.dart';
import '../services/media_store_service.dart';

/// Service locator. Every layer is built once and handed to the BLoCs, which
/// keeps widgets free of construction logic and makes the dependency graph
/// explicit in one place.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies({required bool firebaseReady}) async {
  getIt
    ..registerSingleton<AppDatabase>(AppDatabase())
    ..registerLazySingleton<FeedbackDao>(() => FeedbackDao(getIt<AppDatabase>()))
    ..registerLazySingleton<MediaStoreService>(MediaStoreService.new)
    ..registerLazySingleton<DeviceInfoService>(DeviceInfoService.new)
    ..registerLazySingleton<BiometricService>(BiometricService.new)
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepository(
        dao: getIt<FeedbackDao>(),
        mediaStore: getIt<MediaStoreService>(),
        deviceInfo: getIt<DeviceInfoService>(),
      ),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepository(firebaseReady: firebaseReady),
    )
    ..registerFactory<AuthBloc>(() => AuthBloc(getIt<AuthRepository>()))
    ..registerFactory<FeedbackFormBloc>(
      () => FeedbackFormBloc(
        repository: getIt<FeedbackRepository>(),
        authRepository: getIt<AuthRepository>(),
      ),
    )
    ..registerFactory<EntriesCubit>(
      () => EntriesCubit(getIt<FeedbackRepository>(), getIt<BiometricService>()),
    );
}
