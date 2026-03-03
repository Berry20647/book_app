import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'service_locator/service_locator.dart';
import 'theme/app_theme.dart';
import '../app_router.dart';
import '../features/auth/presentation/view_model/login_view_model/login_view_model.dart';
import '../features/auth/presentation/view_model/register_view_model/register_view_model.dart';
import '../features/home/presentation/view_model/home_view_model/home_view_model.dart';
import '../features/search/presentation/view_model/search_view_model/search_view_model.dart';
import '../features/cart/presentation/view_model/cart_view_model/cart_view_model.dart';
import '../features/profile/presentation/view_model/profile_view_model/profile_view_model.dart';

class BookStoreApp extends StatelessWidget {
  const BookStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginViewModel>(create: (_) => sl<LoginViewModel>()),
        BlocProvider<RegisterViewModel>(create: (_) => sl<RegisterViewModel>()),
        BlocProvider<HomeViewModel>(create: (_) => sl<HomeViewModel>()),
        BlocProvider<SearchViewModel>(create: (_) => sl<SearchViewModel>()),
        BlocProvider<CartViewModel>(
          create: (_) => sl<CartViewModel>()..add(CartLoadRequested()),
        ),
        BlocProvider<ProfileViewModel>(
          create: (_) => sl<ProfileViewModel>()..add(ProfileLoadRequested()),
        ),
      ],
      child: MaterialApp.router(
        title: 'Book Store',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
