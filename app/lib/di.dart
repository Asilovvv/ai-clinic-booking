import 'package:get_it/get_it.dart';

import 'package:ai_clinic/auth/data/auth_data_source.dart';
import 'package:ai_clinic/auth/data/auth_repository_impl.dart';
import 'package:ai_clinic/auth/domain/auth_repository.dart';
import 'package:ai_clinic/auth/domain/auth_use_case.dart';
import 'package:ai_clinic/booking/data/booking_data_source.dart';
import 'package:ai_clinic/booking/data/booking_repository_impl.dart';
import 'package:ai_clinic/booking/domain/booking_repository.dart';
import 'package:ai_clinic/booking/domain/booking_use_case.dart';
import 'package:ai_clinic/catalog/data/catalog_data_source.dart';
import 'package:ai_clinic/catalog/data/catalog_repository_impl.dart';
import 'package:ai_clinic/catalog/domain/catalog_repository.dart';
import 'package:ai_clinic/catalog/domain/catalog_use_case.dart';
import 'package:ai_clinic/chat/data/chat_data_source.dart';
import 'package:ai_clinic/chat/data/chat_repository_impl.dart';
import 'package:ai_clinic/chat/domain/chat_repository.dart';
import 'package:ai_clinic/chat/domain/chat_use_case.dart';
import 'package:ai_clinic/core/api_client.dart';
import 'package:ai_clinic/core/clock.dart';
import 'package:ai_clinic/owner/data/owner_data_source.dart';
import 'package:ai_clinic/owner/data/owner_repository_impl.dart';
import 'package:ai_clinic/owner/domain/owner_repository.dart';
import 'package:ai_clinic/owner/domain/owner_use_case.dart';
import 'package:ai_clinic/settings/data/settings_data_source.dart';
import 'package:ai_clinic/settings/data/settings_repository_impl.dart';
import 'package:ai_clinic/settings/domain/settings_repository.dart';
import 'package:ai_clinic/settings/domain/settings_use_case.dart';

/// The service locator: the one place that knows which class implements what.
/// Screens and blocs ask it for a use case: `sl<CatalogUseCase>()`.
GetIt sl = GetIt.instance;

/// Builds the chain of every feature, from the outside in:
/// ApiClient → data source → repository → use case.
///
/// The app calls it once in `main`. Tests pass an in-memory server as [api] and a
/// fixed [clock]; a test that needs two servers at once gives each its own [locator].
void setupLocator({ApiClient? api, AppClock clock = const AppClock(), GetIt? locator}) {
  final di = locator ?? sl;
  // A second start (the next test, a hot restart) replaces what the first one registered.
  di.allowReassignment = true;

  // Core: one HTTP client for the whole app, it carries the session token.
  di.registerLazySingleton<ApiClient>(() => api ?? ApiClient());
  di.registerLazySingleton<AppClock>(() => clock);

  // Data sources: the server (remote) and the device (local).
  di.registerLazySingleton(() => AuthDataSourceRemote(di()));
  di.registerLazySingleton(() => AuthDataSourceLocal());
  di.registerLazySingleton(() => SettingsDataSourceLocal());
  di.registerLazySingleton(() => CatalogDataSourceRemote(di()));
  di.registerLazySingleton(() => BookingDataSourceRemote(di()));
  di.registerLazySingleton(() => ChatDataSourceRemote(di()));
  di.registerLazySingleton(() => OwnerDataSourceRemote(di()));

  // Repositories: the domain asks for the contract, the data layer gives the implementation.
  di.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remote: di(), local: di()));
  di.registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(local: di(), api: di()));
  di.registerLazySingleton<CatalogRepository>(() => CatalogRepositoryImpl(remote: di()));
  di.registerLazySingleton<BookingRepository>(() => BookingRepositoryImpl(remote: di()));
  di.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(remote: di()));
  di.registerLazySingleton<OwnerRepository>(() => OwnerRepositoryImpl(remote: di()));

  // Use cases: what blocs and screens work with.
  di.registerLazySingleton(() => AuthUseCase(di()));
  di.registerLazySingleton(() => SettingsUseCase(di()));
  di.registerLazySingleton(() => CatalogUseCase(di()));
  di.registerLazySingleton(() => BookingUseCase(di()));
  di.registerLazySingleton(() => ChatUseCase(di(), di()));
  di.registerLazySingleton(() => OwnerUseCase(di()));
}
