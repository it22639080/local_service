import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../data/models/provider_application_model.dart';
import '../providers/provider_application_provider.dart';
import '../widgets/provider_document_upload_placeholder.dart';
import '../widgets/service_category_selector.dart';

class ProviderApplicationScreen extends ConsumerStatefulWidget {
  const ProviderApplicationScreen({super.key});

  @override
  ConsumerState<ProviderApplicationScreen> createState() =>
      _ProviderApplicationScreenState();
}

class _ProviderApplicationScreenState
    extends ConsumerState<ProviderApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _experienceController = TextEditingController(text: '0');
  final _priceMinController = TextEditingController();
  final _priceMaxController = TextEditingController();
  final _addressController = TextEditingController(text: 'Colombo, Sri Lanka');
  final _radiusController = TextEditingController(text: '10');
  final Set<String> _categoryIds = {};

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
    final categoriesState = ref.watch(categoriesProvider);
    final actionState = ref.watch(providerApplicationActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading:
            const AppBackButton(fallbackRoute: AppRoutes.providerDashboard),
        title: const Text('Provider application'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Grow with FixMate',
                subtitle: 'Create your provider profile for admin approval.',
                icon: Icons.business_center_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              _Section(
                title: 'Business details',
                children: [
                  CustomTextField(
                    label: 'Business name',
                    controller: _businessNameController,
                    validator: (value) {
                      final required = Validators.required(
                        value,
                        fieldName: 'Business name',
                      );
                      if (required != null) return required;
                      return value!.trim().length < 3
                          ? 'Business name must be at least 3 characters'
                          : null;
                    },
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
                      return value!.trim().length < 20
                          ? 'Bio must be at least 20 characters'
                          : null;
                    },
                  ),
                  const SizedBox(height: AppSizes.md),
                  CustomTextField(
                    label: 'Experience years',
                    controller: _experienceController,
                    keyboardType: TextInputType.number,
                    validator: (value) => _requiredNumber(value, 'Experience'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              _Section(
                title: 'Service categories',
                children: [
                  categoriesState.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (error, stackTrace) => Text(
                      error.toString(),
                      style: const TextStyle(color: AppColors.danger),
                    ),
                    data: (categories) => ServiceCategorySelector(
                      categories: categories,
                      selectedIds: _categoryIds,
                      onChanged: (value) {
                        setState(() {
                          _categoryIds
                            ..clear()
                            ..addAll(value);
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              _Section(
                title: 'Pricing',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Minimum price',
                          controller: _priceMinController,
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              _requiredNumber(value, 'Minimum price'),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: CustomTextField(
                          label: 'Maximum price',
                          controller: _priceMaxController,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final error =
                                _requiredNumber(value, 'Maximum price');
                            if (error != null) return error;
                            final min =
                                double.tryParse(_priceMinController.text) ?? 0;
                            final max = double.tryParse(value ?? '') ?? 0;
                            return max <= min
                                ? 'Max price must be greater than min'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              _Section(
                title: 'Location and service area',
                children: [
                  CustomTextField(
                    label: 'Address',
                    controller: _addressController,
                    validator: (value) =>
                        Validators.required(value, fieldName: 'Address'),
                  ),
                  const SizedBox(height: AppSizes.md),
                  CustomTextField(
                    label: 'Service radius km',
                    controller: _radiusController,
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _requiredNumber(value, 'Service radius'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),
              const ProviderDocumentUploadPlaceholder(),
              const SizedBox(height: AppSizes.xl),
              CustomButton(
                label: 'Submit application',
                isLoading: actionState.isLoading,
                onPressed: actionState.isLoading ? null : _submit,
              ),
              if (actionState.hasError) ...[
                const SizedBox(height: AppSizes.md),
                Text(
                  actionState.error.toString(),
                  style: const TextStyle(color: AppColors.danger),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String? _requiredNumber(String? value, String field) {
    final required = Validators.required(value, fieldName: field);
    if (required != null) return required;
    final number = double.tryParse(value ?? '');
    if (number == null || number < 0) return '$field must be 0 or greater';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one category.')),
      );
      return;
    }

    final profile =
        await ref.read(providerApplicationActionProvider.notifier).apply(
              ProviderApplicationModel(
                businessName: _businessNameController.text.trim(),
                bio: _bioController.text.trim(),
                experienceYears: int.tryParse(_experienceController.text) ?? 0,
                priceMin: double.tryParse(_priceMinController.text) ?? 0,
                priceMax: double.tryParse(_priceMaxController.text) ?? 0,
                address: _addressController.text.trim(),
                latitude: 6.9271,
                longitude: 79.8612,
                serviceRadius: int.tryParse(_radiusController.text) ?? 10,
                categoryIds: _categoryIds.toList(),
              ),
            );
    if (profile != null && mounted) {
      ref.invalidate(providerProfileProvider);
      context.go(AppRoutes.providerApplicationStatus);
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSizes.md),
          ...children,
        ],
      ),
    );
  }
}
