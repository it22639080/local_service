import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const SizedBox(height: AppSizes.xl),
              const AppGradientHeader(
                leading: AppBackButton(
                  fallbackRoute: AppRoutes.onboarding,
                  color: Colors.white,
                ),
                title: 'Welcome back',
                subtitle: 'Sign in to book trusted local service providers.',
                icon: Icons.home_repair_service_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              AppCard(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      label: 'Email',
                      hint: 'you@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomTextField(
                      label: 'Password',
                      hint: 'Enter your password',
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: Validators.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomButton(
                      label: 'Sign in',
                      icon: Icons.arrow_forward,
                      isLoading: authState.isLoading,
                      onPressed: authState.isLoading ? null : _login,
                    ),
                    if (authState.hasError) ...[
                      const SizedBox(height: AppSizes.md),
                      Text(
                        authState.error.toString(),
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              CustomButton(
                label: 'Create an account',
                variant: CustomButtonVariant.outline,
                onPressed: () => context.push(AppRoutes.roleSelection),
              ),
              const SizedBox(height: AppSizes.md),
              CustomButton(
                label: 'Demo customer preview',
                variant: CustomButtonVariant.secondary,
                onPressed: () => context.go(AppRoutes.customerHome),
              ),
              const SizedBox(height: AppSizes.md),
              CustomButton(
                label: 'Demo provider preview',
                variant: CustomButtonVariant.outline,
                onPressed: () => context.go(AppRoutes.providerDashboard),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (success && mounted) {
      final user = ref.read(authControllerProvider).valueOrNull;
      context.go(
        user?.role == 'PROVIDER'
            ? AppRoutes.providerDashboard
            : AppRoutes.customerHome,
      );
    }
  }
}
