import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../providers/presentation/providers/provider_provider.dart';
import '../../data/models/create_booking_request_model.dart';
import '../providers/booking_provider.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({
    super.key,
    required this.providerId,
    this.categoryId,
  });

  final String providerId;
  final String? categoryId;

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController(text: 'Colombo, Sri Lanka');
  final _priceController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedCategoryId;
  String _paymentMethod = 'cash';

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.categoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(bookingActionProvider);
    final providerState = ref.watch(providerDetailsProvider(widget.providerId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.nearbyProviders),
        title: const Text('Book service'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Create booking',
                subtitle:
                    'Send a clear service request. The provider can accept or reject it.',
                icon: Icons.calendar_month_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              providerState.when(
                loading: () => const LinearProgressIndicator(),
                error: (error, stackTrace) => Text(
                  'Could not load provider categories: $error',
                  style: const TextStyle(color: AppColors.danger),
                ),
                data: (provider) {
                  final categories = provider.categories;
                  if (categories.isEmpty) {
                    return const Text(
                      'This provider has no service categories available.',
                      style: TextStyle(color: AppColors.danger),
                    );
                  }

                  final categoryIds =
                      categories.map((category) => category.id).toSet();
                  if (_selectedCategoryId == null ||
                      !categoryIds.contains(_selectedCategoryId)) {
                    _selectedCategoryId = categories.first.id;
                  }

                  return DropdownButtonFormField<String>(
                    value: _selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Service category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: categories
                        .map(
                          (category) => DropdownMenuItem<String>(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategoryId = value);
                    },
                    validator: (value) => value == null || value.isEmpty
                        ? 'Please select a service category'
                        : null,
                  );
                },
              ),
              const SizedBox(height: AppSizes.md),
              CustomTextField(
                label: 'Service title',
                hint: 'Fix leaking kitchen sink',
                controller: _titleController,
                validator: (value) => Validators.required(
                  value,
                  fieldName: 'Service title',
                ),
              ),
              const SizedBox(height: AppSizes.md),
              CustomTextField(
                label: 'Description',
                hint: 'Describe the issue in detail',
                controller: _descriptionController,
                maxLines: 4,
                validator: (value) {
                  final required = Validators.required(
                    value,
                    fieldName: 'Description',
                  );
                  if (required != null) return required;
                  if (value!.trim().length < 10) {
                    return 'Description must be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSizes.md),
              CustomTextField(
                label: 'Address',
                controller: _addressController,
                validator: (value) => Validators.required(
                  value,
                  fieldName: 'Address',
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        _selectedDate == null
                            ? 'Select date'
                            : '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule_outlined),
                      label: Text(
                        _selectedTime == null
                            ? 'Select time'
                            : _selectedTime!.format(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              CustomTextField(
                label: 'Estimated price optional',
                hint: '5000',
                controller: _priceController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSizes.md),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'cash', label: Text('Cash')),
                  ButtonSegment(value: 'online', label: Text('Online later')),
                ],
                selected: {_paymentMethod},
                onSelectionChanged: (value) {
                  setState(() => _paymentMethod = value.first);
                },
              ),
              const SizedBox(height: AppSizes.xl),
              CustomButton(
                label: 'Submit booking request',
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

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
      initialDate: now,
    );
    if (value != null) setState(() => _selectedDate = value);
  }

  Future<void> _pickTime() async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (value != null) setState(() => _selectedTime = value);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time.')),
      );
      return;
    }
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a service category.')),
      );
      return;
    }

    final booking = await ref.read(bookingActionProvider.notifier).create(
          CreateBookingRequestModel(
            providerId: widget.providerId,
            categoryId: _selectedCategoryId!,
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            address: _addressController.text.trim(),
            latitude: sampleLatitude,
            longitude: sampleLongitude,
            scheduledDate: _selectedDate!,
            scheduledTime:
                '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
            estimatedPrice: double.tryParse(_priceController.text),
            paymentMethod: _paymentMethod,
          ),
        );
    if (booking != null && mounted) {
      context.go(AppRoutes.bookingConfirmation);
    }
  }
}
