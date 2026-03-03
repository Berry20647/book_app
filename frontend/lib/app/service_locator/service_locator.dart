import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_service.dart';
import '../shared_pref/token_shared_pref.dart';

import '../../features/auth/data/data_source/remote_datasource/auth_remote_datasource.dart';
import '../../features/auth/data/repository/auth_repository_impl.dart';
import '../../features/auth/domain/repository/auth_repository.dart';
import '../../features/auth/domain/use_case/login_usecase.dart';
import '../../features/auth/domain/use_case/register_usecase.dart';
import '../../features/auth/domain/use_case/logout_usecase.dart';
import '../../features/auth/presentation/view_model/login_view_model/login_view_model.dart';
import '../../features/auth/presentation/view_model/register_view_model/register_view_model.dart';

import '../../features/home/data/data_source/remote_datasource/book_remote_datasource.dart';
import '../../features/home/data/repository/book_repository_impl.dart';
import '../../features/home/domain/repository/book_repository.dart';
import '../../features/home/domain/use_case/get_recommended_books_usecase.dart';
import '../../features/home/domain/use_case/get_books_by_category_usecase.dart';
import '../../features/home/presentation/view_model/home_view_model/home_view_model.dart';

import '../../features/search/domain/use_case/search_books_usecase.dart';
import '../../features/search/presentation/view_model/search_view_model/search_view_model.dart';

import '../../features/book_detail/presentation/view_model/book_detail_view_model/book_detail_view_model.dart';

import '../../features/cart/data/data_source/remote_datasource/cart_remote_datasource.dart';
import '../../features/cart/data/repository/cart_repository_impl.dart';
import '../../features/cart/domain/repository/cart_repository.dart';
import '../../features/cart/presentation/view_model/cart_view_model/cart_view_model.dart';

import '../../features/profile/data/data_source/remote_datasource/profile_remote_datasource.dart';
import '../../features/profile/presentation/view_model/profile_view_model/profile_view_model.dart';

import '../../sensors/sensor_service.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => TokenSharedPref(sl()));
  sl.registerLazySingleton(() => ApiService(tokenSharedPref: sl()));
  sl.registerLazySingleton(() => sl<ApiService>().dio);

  sl.registerLazySingleton(() => SensorService());

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<BookRemoteDataSource>(
    () => BookRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), tokenSharedPref: sl()),
  );
  sl.registerLazySingleton<BookRepository>(
    () => BookRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetRecommendedBooksUseCase(sl()));
  sl.registerLazySingleton(() => GetBooksByCategoryUseCase(sl()));
  sl.registerLazySingleton(() => SearchBooksUseCase(sl()));

  sl.registerFactory(() => LoginViewModel(loginUseCase: sl()));
  sl.registerFactory(() => RegisterViewModel(registerUseCase: sl()));
  sl.registerFactory(
    () => HomeViewModel(getRecommendedBooks: sl(), getBooksByCategory: sl()),
  );
  sl.registerFactory(() => SearchViewModel(searchBooksUseCase: sl()));
  sl.registerFactory(() => BookDetailViewModel(bookRepository: sl()));
  sl.registerFactory(() => CartViewModel(cartRepository: sl()));
  sl.registerFactory(() => ProfileViewModel(remoteDataSource: sl()));
}
