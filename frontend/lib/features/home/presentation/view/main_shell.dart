import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../cart/presentation/view_model/cart_view_model/cart_view_model.dart';

class MainShell extends StatelessWidget {
  final int currentIndex;
  final Widget child;
  final void Function(int) onTabChanged;

  const MainShell({
    super.key,
    required this.currentIndex,
    required this.child,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BlocBuilder<CartViewModel, CartState>(
        builder: (context, cartState) {
          return BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTabChanged,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primaryGreen,
            unselectedItemColor: AppColors.grey,
            backgroundColor: AppColors.white,
            elevation: 8,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.search),
                activeIcon: Icon(Icons.search),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: cartState.itemCount > 0,
                  label: Text(
                    '${cartState.itemCount}',
                    style: const TextStyle(color: AppColors.white, fontSize: 10),
                  ),
                  backgroundColor: AppColors.primaryGreen,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                activeIcon: Badge(
                  isLabelVisible: cartState.itemCount > 0,
                  label: Text(
                    '${cartState.itemCount}',
                    style: const TextStyle(color: AppColors.white, fontSize: 10),
                  ),
                  backgroundColor: AppColors.primaryGreen,
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
