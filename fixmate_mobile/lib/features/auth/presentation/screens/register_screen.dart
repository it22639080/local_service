import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String get _selectedRole => LocalStorageService.selectedRole ?? 'CUSTOMER';

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = _selectedRole;
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.roleSelection),
        title: const Text('Create account'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Join FixMate', style: AppTextStyles.h1),
                  ),
                  StatusBadge(
                    label: role == 'PROVIDER' ? 'Provider preview' : 'Customer',
                    icon: role == 'PROVIDER'
                        ? Icons.work_outline
                        : Icons.person_outline,
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                'Phase 8 registers customer accounts. Provider onboarding stays for Phase 9.',
                style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: AppSizes.xl),
              AppCard(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Full name',
                      controller: _fullNameController,
                      textInputAction: TextInputAction.next,
                      validator: (value) => Validators.required(
                        value,
                        fieldName: 'Full name',
                      ),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomTextField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomTextField(
                      label: 'Phone',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomTextField(
                      label: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    const SizedBox(height: AppSizes.md),
                    CustomTextField(
                      label: 'Confirm password',
                      controller: _confirmPasswordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      validator: (value) => Validators.confirmPassword(
                        value,
                        _passwordController.text,
                      ),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    CustomButton(
                      label: 'Create customer account',
                      icon: Icons.check_circle_outline,
                      isLoading: authState.isLoading,
                      onPressed: authState.isLoading ? null : _register,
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
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: const Text('Already have an account? Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await ref.read(authControllerProvider.notifier).register(
          fullName: _fullNameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          password: _passwordController.text,
          role: _selectedRole == 'PROVIDER' ? 'PROVIDER' : 'CUSTOMER',
        );
    if (success && mounted) {
      context.go(
        _selectedRole == 'PROVIDER'
            ? AppRoutes.providerApplication
            : AppRoutes.customerHome,
      );
    }
  }
}
