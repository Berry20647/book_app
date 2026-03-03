import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_strings.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../view_model/register_view_model/register_view_model.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: BlocListener<RegisterViewModel, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            context.go('/home');
          } else if (state is RegisterFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  decoration: const BoxDecoration(
                    gradient: AppColors.greenGradient,
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.person_add_rounded, size: 64, color: AppColors.white),
                      const SizedBox(height: 8),
                      Text('Create Account', style: AppTextStyles.headingLarge.copyWith(color: AppColors.white)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Text('Join Book Store', style: AppTextStyles.headingMedium),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _nameController,
                          validator: (v) => v == null || v.length < 2 ? 'Min 2 characters' : null,
                          decoration: _inputDecoration(AppStrings.name, Icons.person_outline),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => v == null || v.isEmpty ? 'Email is required' : null,
                          decoration: _inputDecoration(AppStrings.email, Icons.email_outlined),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
                          decoration: _inputDecoration(AppStrings.password, Icons.lock_outline).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppColors.grey),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirm,
                          validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
                          decoration: _inputDecoration(AppStrings.confirmPassword, Icons.lock_outline).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: AppColors.grey),
                              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        BlocBuilder<RegisterViewModel, RegisterState>(
                          builder: (context, state) {
                            return SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: DecoratedBox(
                                decoration: BoxDecoration(gradient: AppColors.greenGradient, borderRadius: BorderRadius.circular(12)),
                                child: ElevatedButton(
                                  onPressed: state is RegisterLoading ? null : _onRegister,
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                                  child: state is RegisterLoading
                                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
                                      : Text(AppStrings.register, style: AppTextStyles.buttonText),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(AppStrings.alreadyHaveAccount, style: AppTextStyles.bodyMedium),
                            GestureDetector(onTap: () => context.go('/login'), child: Text('Login', style: AppTextStyles.linkText)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primaryGreen),
      labelStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lightGreen)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.grey.withValues(alpha: 0.3))),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error)),
    );
  }

  void _onRegister() {
    if (_formKey.currentState!.validate()) {
      context.read<RegisterViewModel>().add(
        RegisterRequested(name: _nameController.text.trim(), email: _emailController.text.trim(), password: _passwordController.text),
      );
    }
  }
}
