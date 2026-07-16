import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../provider_application/data/models/provider_application_model.dart';
import '../../../provider_application/data/models/provider_profile_model.dart';
import '../../../provider_application/presentation/providers/provider_application_provider.dart';
import '../../../provider_application/presentation/widgets/service_category_selector.dart';
import '../providers/provider_dashboard_provider.dart';
import '../widgets/provider_status_card.dart';

class ProviderServiceProfileScreen extends ConsumerStatefulWidget {
  const ProviderServiceProfileScreen({super.key});

  @override
  ConsumerState<ProviderServiceProfileScreen> createState() =>
      _ProviderServiceProfileScreenState();
}

class _ProviderServiceProfileScreenState
    extends ConsumerState<ProviderServiceProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _experienceController = TextEditingController();
  final _priceMinController = TextEditingController();
  final _priceMaxController = TextEditingController();
  final _addressController = TextEditingController();
  final _radiusController = TextEditingController();

  String? _loadedProfileId;
  Set<String> _selectedCategoryIds = {};

  @override
  void dispose() {
    _businessNameController.dispose();
    _bioController.dispose();
    _experienceController.dispose();
    _priceMinController.dispose();
    _priceMaxController.dispose();
    _addressController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(providerProfileProvider);
    final categoriesState = ref.watch(categoriesProvider);
    final actionState = ref.watch(providerApplicationActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Service Profile'),
      ),
      body: SafeArea(
        child: profileState.when(
          loading: () => const LoadingWidget(message: 'Loading profile...'),
          error: (error, stackTrace) => Padding(
            padding: AppSizes.pagePadding,
            child: ErrorStateWidget(
              error: 'Create your provider application to continue.',
              onRetry: () => context.push(AppRoutes.providerApplication),
            ),
          ),
          data: (profile) {
            _syncProfile(profile);
            return Form(
              key: _formKey,
              child: ListView(
                padding: AppSizes.pagePadding,
                children: [
                  AppGradientHeader(
                    title: profile.businessName,
                    subtitle: 'Keep your service details ready for customers.',
                    icon: Icons.manage_accounts_outlined,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  ProviderStatusCard(
                    status: profile.approvalStatus,
                    businessName: profile.businessName,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  CustomTextField(
                    label: 'Business name',
                    controller: _businessNameController,
                    validator: (value) =>
                        Validators.required(value, fieldName: 'Business name'),
                  ),
                  const SizedBox(height: AppSizes.md),
                  CustomTextField(
                    label: 'Bio',
                    controller: _bioController,
                    maxLines: 4,
                    validator: (value) {
                      final required =
                          Validators.required(value, fieldName: 'Bio');
                      if (required != null) return required;
                      if (value!.trim().length < 20) {
                        return 'Bio must be at least 20 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Experience',
                          controller: _experienceController,
                          keyboardType: TextInputType.number,
                          validator: _numberValidator('Experience'),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: CustomTextField(
                          label: 'Radius km',
                          controller: _radiusController,
                          keyboardType: TextInputType.number,
                          validator: _numberValidator('Service radius'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Min price',
                          controller: _priceMinController,
                          keyboardType: TextInputType.number,
                          validator: _numberValidator('Minimum price'),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: CustomTextField(
                          label: 'Max price',
                          controller: _priceMaxController,
                          keyboardType: TextInputType.number,
                          validator: _maxPriceValidator,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  CustomTextField(
                    label: 'Service address',
                    controller: _addressController,
                    maxLines: 2,
                    validator: (value) =>
                        Validators.required(value, fieldName: 'Address'),
                  ),
                  const SizedBox(height: AppSizes.lg),
                  categoriesState.when(
                    loading: () => const LoadingWidget(
                      message: 'Loading service categories...',
                    ),
                    error: (error, stackTrace) => ErrorStateWidget(
                      error: error.toString(),
                      onRetry: () => ref.invalidate(categoriesProvider),
                    ),
                    data: (categories) => ServiceCategorySelector(
                      categories: categories,
                      selectedIds: _selectedCategoryIds,
                      onChanged: (ids) {
                        setState(() => _selectedCategoryIds = ids);
                      },
                    ),
                  ),
                  const SizedBox(height: AppSizes.xl),
                  CustomButton(
                    label: 'Save service profile',
                    icon: Icons.save_outlined,
                    isLoading: actionState.isLoading,
                    onPressed: actionState.isLoading
                        ? null
                        : () => _saveProfile(context, ref, profile),
                  ),
                  const SizedBox(height: AppSizes.md),
                  CustomButton(
                    label: 'Logout',
                    icon: Icons.logout_outlined,
                    variant: CustomButtonVariant.outline,
                    onPressed: () => _logout(context, ref),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _syncProfile(ProviderProfileModel profile) {
    if (_loadedProfileId == profile.id) return;
    _loadedProfileId = profile.id;
    _businessNameController.text = profile.businessName;
    _bioController.text = profile.bio ?? '';
    _experienceController.text = profile.experienceYears.toString();
    _priceMinController.text = (profile.priceMin ?? 0).toStringAsFixed(0);
    _priceMaxController.text = (profile.priceMax ?? 0).toStringAsFixed(0);
    _addressController.text = profile.address ?? '';
    _radiusController.text = profile.serviceRadius.toStringAsFixed(0);
    _selectedCategoryIds =
        profile.categories.map((category) => category.id).toSet();
  }

  String? Function(String?) _numberValidator(String fieldName) {
    return (value) {
      final required = Validators.required(value, fieldName: fieldName);
      if (required != null) return required;
      final number = double.tryParse(value!.trim());
      if (number == null || number < 0) return 'Enter a valid number';
      return null;
    };
  }

  String? _maxPriceValidator(String? value) {
    final required = Validators.required(value, fieldName: 'Maximum price');
    if (required != null) return required;
    final maxPrice = double.tryParse(value!.trim());
    final minPrice = double.tryParse(_priceMinController.text.trim());
    if (maxPrice == null || maxPrice < 0) return 'Enter a valid number';
    if (minPrice != null && maxPrice <= minPrice) {
      return 'Maximum price must be greater than minimum price';
    }
    return null;
  }

  Future<void> _saveProfile(
    BuildContext context,
    WidgetRef ref,
    ProviderProfileModel profile,
  ) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one category.')),
      );
      return;
    }

    final request = ProviderApplicationModel(
      businessName: _businessNameController.text.trim(),
      bio: _bioController.text.trim(),
      experienceYears: int.parse(_experienceController.text.trim()),
      priceMin: double.parse(_priceMinController.text.trim()),
      priceMax: double.parse(_priceMaxController.text.trim()),
      address: _addressController.text.trim(),
      latitude: profile.latitude ?? 6.9271,
      longitude: profile.longitude ?? 79.8612,
      serviceRadius: double.parse(_radiusController.text.trim()).round(),
      categoryIds: _selectedCategoryIds.toList(),
    );
    final result = await ref
        .read(providerApplicationActionProvider.notifier)
        .update(request);
    if (!context.mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save profile.')),
      );
      return;
    }
    ref.invalidate(providerProfileProvider);
    ref.invalidate(providerDashboardProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Service profile updated.')),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('You will be signed out of your provider account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    ref.invalidate(providerProfileProvider);
    ref.invalidate(providerDashboardProvider);
    if (context.mounted) context.go(AppRoutes.login);
  }
}
