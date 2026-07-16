import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../providers/provider_provider.dart';

class ProviderFilterSheet extends StatefulWidget {
  const ProviderFilterSheet({
    super.key,
    required this.initialFilters,
  });

  final ProviderFilters initialFilters;

  @override
  State<ProviderFilterSheet> createState() => _ProviderFilterSheetState();
}

class _ProviderFilterSheetState extends State<ProviderFilterSheet> {
  late double _radius = widget.initialFilters.radius;
  late double _rating = widget.initialFilters.minRating ?? 0;
  final _priceMinController = TextEditingController();
  final _priceMaxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _priceMinController.text =
        widget.initialFilters.priceMin?.round().toString() ?? '';
    _priceMaxController.text =
        widget.initialFilters.priceMax?.round().toString() ?? '';
  }

  @override
  void dispose() {
    _priceMinController.dispose();
    _priceMaxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter providers', style: AppTextStyles.h2),
            const SizedBox(height: AppSizes.lg),
            Text('Radius: ${_radius.round()} km', style: AppTextStyles.h4),
            Slider(
              value: _radius,
              min: 2,
              max: 50,
              divisions: 24,
              onChanged: (value) => setState(() => _radius = value),
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              _rating == 0
                  ? 'Minimum rating: Any'
                  : 'Minimum rating: ${_rating.toStringAsFixed(1)}',
              style: AppTextStyles.h4,
            ),
            Slider(
              value: _rating,
              min: 0,
              max: 5,
              divisions: 10,
              onChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: AppSizes.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceMinController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Min price'),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: TextField(
                    controller: _priceMaxController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Max price'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.lg),
            CustomButton(
              label: 'Apply filters',
              onPressed: () {
                Navigator.of(context).pop(
                  widget.initialFilters.copyWith(
                    radius: _radius,
                    minRating: _rating == 0 ? null : _rating,
                    clearRating: _rating == 0,
                    priceMin: double.tryParse(_priceMinController.text),
                    priceMax: double.tryParse(_priceMaxController.text),
                    clearPrice: _priceMinController.text.isEmpty &&
                        _priceMaxController.text.isEmpty,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
