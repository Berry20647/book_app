import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'app/service_locator/service_locator.dart';
import 'features/auth/presentation/view/login_view.dart';
import 'features/auth/presentation/view/register_view.dart';
import 'features/book_detail/presentation/view/book_detail_view.dart';
import 'features/book_detail/presentation/view_model/book_detail_view_model/book_detail_view_model.dart';
import 'features/cart/presentation/view/cart_view.dart';
import 'features/home/domain/entity/book_entity.dart';
import 'features/home/presentation/view/home_view.dart';
import 'features/home/presentation/view/main_shell.dart';
import 'features/profile/presentation/view/profile_view.dart';
import 'features/search/presentation/view/search_view.dart';
import 'features/splash/presentation/view/splash_view.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashView()),
      GoRoute(path: '/login', builder: (context, state) => const LoginView()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterView()),
      ShellRoute(
        builder: (context, state, child) {
          final location = state.uri.path;
          int index = 0;
          if (location.startsWith('/home/search')) {
            index = 1;
          } else if (location.startsWith('/cart')) {
            index = 2;
          } else if (location.startsWith('/profile')) {
            index = 3;
          }
          return MainShell(
            currentIndex: index,
            onTabChanged: (i) {
              switch (i) {
                case 0: context.go('/home');
                case 1: context.go('/home/search');
                case 2: context.go('/cart');
                case 3: context.go('/profile');
              }
            },
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeView(),
            routes: [
              GoRoute(path: 'search', builder: (context, state) => const SearchView()),
              GoRoute(
                path: 'book-detail',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final book = state.extra as BookEntity?;
                  return BlocProvider(
                    create: (_) {
                      final vm = sl<BookDetailViewModel>();
                      if (book != null) {
                        vm.add(BookDetailLoadWithEntity(book));
                      }
                      return vm;
                    },
                    child: BookDetailView(book: book),
                  );
                },
              ),
            ],
          ),
          GoRoute(path: '/cart', builder: (context, state) => const CartView()),
          GoRoute(path: '/profile', builder: (context, state) => const ProfileView()),
        ],
      ),
    ],
  );
}
