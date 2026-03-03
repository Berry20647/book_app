import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_strings.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../../../../app/shared_pref/token_shared_pref.dart';
import '../../../../app/service_locator/service_locator.dart';
import '../../../auth/data/data_source/remote_datasource/auth_remote_datasource.dart';
import '../view_model/profile_view_model/profile_view_model.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});
  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String _userName = 'Reader';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    context.read<ProfileViewModel>().add(ProfileLoadRequested());
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      final data = jsonDecode(userData);
      setState(() {
        _userName = data['name'] ?? 'Reader';
        _userEmail = data['email'] ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
              decoration: const BoxDecoration(
                gradient: AppColors.greenGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: AppColors.white.withValues(alpha: 0.3),
                    child: Text(
                      _userName.isNotEmpty ? _userName[0].toUpperCase() : 'R',
                      style: AppTextStyles.headingLarge.copyWith(color: AppColors.white, fontSize: 36),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(_userName, style: AppTextStyles.headingMedium.copyWith(color: AppColors.white)),
                  const SizedBox(height: 4),
                  Text(_userEmail, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white.withValues(alpha: 0.8))),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _showEditProfileDialog(context),
                    icon: const Icon(Icons.edit, color: AppColors.white, size: 18),
                    label: Text(AppStrings.editProfile, style: AppTextStyles.bodySmall.copyWith(color: AppColors.white)),
                    style: OutlinedButton.styleFrom(side: BorderSide(color: AppColors.white.withValues(alpha: 0.5)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildMenuItem(Icons.shopping_bag_outlined, AppStrings.myOrders, 'View your order history', () => _showOrdersSheet(context)),
                  _buildMenuItem(Icons.favorite_border, AppStrings.wishlist, 'Your saved books', () => _showWishlistSheet(context)),
                  _buildMenuItem(Icons.info_outline, AppStrings.about, 'About this app', () => _showAboutDialog(context)),
                  const SizedBox(height: 16),
                  _buildMenuItem(Icons.logout, AppStrings.logout, 'Sign out of your account', () => _showLogoutDialog(context), isDestructive: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, VoidCallback onTap, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))]),
      child: ListTile(
        leading: Icon(icon, color: isDestructive ? AppColors.error : AppColors.primaryGreen),
        title: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600, color: isDestructive ? AppColors.error : AppColors.darkText)),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        trailing: Icon(Icons.chevron_right, color: isDestructive ? AppColors.error : AppColors.grey),
        onTap: onTap,
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final nameController = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.editProfile, style: AppTextStyles.headingSmall),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: AppStrings.name, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                try {
                  await sl<AuthRemoteDataSource>().updateProfile(newName);
                  final prefs = await SharedPreferences.getInstance();
                  final userData = prefs.getString('user_data');
                  if (userData != null) {
                    final data = jsonDecode(userData);
                    data['name'] = newName;
                    await prefs.setString('user_data', jsonEncode(data));
                  }
                  setState(() => _userName = newName);
                } catch (_) {}
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: Text('Save', style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  void _showOrdersSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7, maxChildSize: 0.9, minChildSize: 0.5, expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: AppColors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(AppStrings.myOrders, style: AppTextStyles.headingSmall)),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<ProfileViewModel, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileLoaded && state.orders.isNotEmpty) {
                    return ListView.builder(
                      controller: scrollController, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: state.orders.length,
                      itemBuilder: (context, index) {
                        final order = state.orders[index];
                        final items = order['items'] as List? ?? [];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.lightGreen.withValues(alpha: 0.3))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text('Order #${index + 1}', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                                  child: Text(order['paymentMethod'] ?? 'N/A', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryGreen))),
                              ]),
                              const SizedBox(height: 8),
                              ...items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text('${item['title']} x${item['quantity']}', style: AppTextStyles.bodySmall))),
                              const Divider(height: 16),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text('Total', style: AppTextStyles.bodyMedium),
                                Text('Rs. ${(order['total'] ?? 0).toStringAsFixed(0)}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                              ]),
                            ],
                          ),
                        );
                      },
                    );
                  }
                  return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.grey.withValues(alpha: 0.3)),
                    const SizedBox(height: 16),
                    Text('No orders yet', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey)),
                  ]));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWishlistSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7, maxChildSize: 0.9, minChildSize: 0.5, expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: AppColors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(AppStrings.wishlist, style: AppTextStyles.headingSmall)),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<ProfileViewModel, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileLoaded && state.wishlist.isNotEmpty) {
                    return ListView.builder(
                      controller: scrollController, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: state.wishlist.length,
                      itemBuilder: (context, index) {
                        final book = state.wishlist[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: book.hasCover
                                    ? CachedNetworkImage(imageUrl: book.coverUrl, width: 50, height: 70, fit: BoxFit.cover,
                                        errorWidget: (c, u, e) => Container(width: 50, height: 70, color: AppColors.lightGreen.withValues(alpha: 0.2), child: const Icon(Icons.menu_book, size: 24, color: AppColors.primaryGreen)))
                                    : Container(width: 50, height: 70, color: AppColors.lightGreen.withValues(alpha: 0.2), child: const Icon(Icons.menu_book, size: 24, color: AppColors.primaryGreen)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(book.title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text(book.author, style: AppTextStyles.bodySmall),
                                Text('Rs. ${book.price.toStringAsFixed(0)}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
                              ])),
                              IconButton(
                                icon: const Icon(Icons.favorite, color: AppColors.error),
                                onPressed: () => context.read<ProfileViewModel>().add(ProfileWishlistToggled(book)),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                  return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.favorite_border, size: 64, color: AppColors.grey.withValues(alpha: 0.3)),
                    const SizedBox(height: 16),
                    Text('No wishlist items yet', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey)),
                  ]));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [const Icon(Icons.menu_book_rounded, color: AppColors.primaryGreen), const SizedBox(width: 8), Text(AppStrings.appName, style: AppTextStyles.headingSmall)]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            Text('A beautiful book store app built with Flutter and clean architecture.', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey)),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.logout, style: AppTextStyles.headingSmall),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await sl<TokenSharedPref>().clear();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Logout', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
