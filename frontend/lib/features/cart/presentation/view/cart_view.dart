import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_strings.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../../../profile/presentation/view_model/profile_view_model/profile_view_model.dart';
import '../view_model/cart_view_model/cart_view_model.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        title: Text('My Cart', style: AppTextStyles.headingSmall),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          BlocBuilder<CartViewModel, CartState>(
            builder: (context, state) {
              if (state is CartLoaded && state.items.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () => _showClearCartDialog(context),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<CartViewModel, CartState>(
        builder: (context, state) {
          if (state is CartLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen));
          }
          if (state is CartError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<CartViewModel>().add(CartLoadRequested()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is CartLoaded) {
            if (state.items.isEmpty) return _buildEmptyCart(context);
            return _buildCartContent(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 100, color: AppColors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 24),
          Text(AppStrings.emptyCart, style: AppTextStyles.headingSmall),
          const SizedBox(height: 8),
          Text('Add some books to get started', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(AppStrings.browseBooks, style: AppTextStyles.buttonText),
          ),
        ],
      ).animate().fadeIn(duration: 300.ms),
    );
  }

  Widget _buildCartContent(BuildContext context, CartLoaded state) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final item = state.items[index];
              return Dismissible(
                key: Key(item.book.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => context.read<CartViewModel>().add(CartItemRemoved(item.book.id)),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.delete, color: AppColors.white),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.book.hasCover
                            ? CachedNetworkImage(imageUrl: item.book.coverUrl, width: 60, height: 80, fit: BoxFit.cover,
                                errorWidget: (c, u, e) => Container(width: 60, height: 80, color: AppColors.lightGreen.withValues(alpha: 0.2), child: const Icon(Icons.menu_book, color: AppColors.primaryGreen)))
                            : Container(width: 60, height: 80, color: AppColors.lightGreen.withValues(alpha: 0.2), child: const Icon(Icons.menu_book, color: AppColors.primaryGreen)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.book.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(item.book.author, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            Text('Rs. ${item.totalPrice.toStringAsFixed(0)}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: AppColors.primaryGreen),
                            onPressed: () => context.read<CartViewModel>().add(CartItemQuantityUpdated(bookId: item.book.id, quantity: item.quantity + 1)),
                            iconSize: 28,
                          ),
                          Text('${item.quantity}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: Icon(Icons.remove_circle_outline, color: item.quantity > 1 ? AppColors.primaryGreen : AppColors.grey),
                            onPressed: item.quantity > 1 ? () => context.read<CartViewModel>().add(CartItemQuantityUpdated(bookId: item.book.id, quantity: item.quantity - 1)) : null,
                            iconSize: 28,
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 50)),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: Column(
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Subtotal', style: AppTextStyles.bodyMedium), Text('Rs. ${state.subtotal.toStringAsFixed(0)}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600))]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Delivery', style: AppTextStyles.bodyMedium), Text('Rs. ${state.delivery.toStringAsFixed(0)}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600))]),
              const Divider(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Total', style: AppTextStyles.headingSmall), Text('Rs. ${state.total.toStringAsFixed(0)}', style: AppTextStyles.headingSmall.copyWith(color: AppColors.primaryGreen))]),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showCheckoutOptions(context, state),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(AppStrings.checkout, style: AppTextStyles.buttonText),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showClearCartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to clear your cart?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () { Navigator.pop(ctx); context.read<CartViewModel>().add(CartCleared()); },
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showCheckoutOptions(BuildContext context, CartLoaded state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment Method', style: AppTextStyles.headingSmall),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.money, color: AppColors.primaryGreen),
              title: const Text('Cash On Delivery'),
              subtitle: const Text('Pay when you receive'),
              onTap: () {
                Navigator.pop(ctx);
                _showDeliveryInfoForm(context, state, 'Cash On Delivery');
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet, color: AppColors.primaryGreen),
              title: const Text('eSewa'),
              subtitle: const Text('Pay with eSewa wallet'),
              onTap: () {
                Navigator.pop(ctx);
                _showDeliveryInfoForm(context, state, 'eSewa');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeliveryInfoForm(BuildContext context, CartLoaded state, String paymentMethod) {
    final addressController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Delivery Details', style: AppTextStyles.headingSmall),
              const SizedBox(height: 6),
              Text('Payment: $paymentMethod', style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey)),
              const SizedBox(height: 20),
              TextFormField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: 'Delivery Address',
                  hintText: 'e.g. Kathmandu, Thamel, Street 5',
                  prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.primaryGreen),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2)),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter your delivery address';
                  if (value.trim().length < 5) return 'Address is too short';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'e.g. 98XXXXXXXX',
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.primaryGreen),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2)),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Please enter your phone number';
                  if (value.trim().length < 10) return 'Enter a valid phone number';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(ctx);
                      _placeOrder(context, state, paymentMethod, addressController.text.trim(), phoneController.text.trim());
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Confirm Order', style: AppTextStyles.buttonText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _placeOrder(BuildContext context, CartLoaded state, String paymentMethod, String address, String phone) {
    final order = {
      'items': state.items.map((item) => {'bookId': item.book.id, 'title': item.book.title, 'quantity': item.quantity, 'price': item.book.price}).toList(),
      'subtotal': state.subtotal,
      'delivery': state.delivery,
      'total': state.total,
      'paymentMethod': paymentMethod,
      'address': address,
      'phone': phone,
    };

    context.read<ProfileViewModel>().add(ProfileOrderAdded(order));
    context.read<CartViewModel>().add(CartCleared());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 80, color: AppColors.primaryGreen),
            const SizedBox(height: 16),
            Text(AppStrings.orderPlaced, style: AppTextStyles.headingSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Payment: $paymentMethod', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey)),
            const SizedBox(height: 4),
            Text('Deliver to: $address', style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text('Phone: $phone', style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey)),
            const SizedBox(height: 8),
            Text('Total: Rs. ${state.total.toStringAsFixed(0)}', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(ctx); context.go('/home'); },
            child: Text('Continue Shopping', style: AppTextStyles.linkText),
          ),
        ],
      ),
    );
  }
}
