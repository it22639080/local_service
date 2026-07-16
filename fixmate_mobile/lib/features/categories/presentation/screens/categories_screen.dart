import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../ads/presentation/widgets/banner_ad_widget.dart';
import '../providers/category_provider.dart';
import '../widgets/category_card.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesState = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('Categories'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(categoriesProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Browse services',
                subtitle:
                    'Choose what you need and find trusted providers nearby.',
                icon: Icons.category_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              categoriesState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading services...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(categoriesProvider),
                ),
                data: (categories) {
                  if (categories.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No categories yet',
                      subtitle: 'Service categories will appear here soon.',
                    );
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: AppSizes.md,
                      mainAxisSpacing: AppSizes.md,
                      childAspectRatio: 1.04,
                    ),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return CategoryCard(
                        category: category,
                        onTap: () => context.push(
                          '${AppRoutes.nearbyProviders}?categoryId=${category.id}',
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: AppSizes.xl),
              const Center(child: BannerAdWidget()),
            ],
          ),
        ),
      ),
    );
  }
}
