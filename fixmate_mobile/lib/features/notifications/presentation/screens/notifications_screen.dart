import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/notification_provider.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsState = ref.watch(notificationsProvider);
    final actionState = ref.watch(notificationActionProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('Notifications'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(notificationsProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Notifications',
                subtitle: 'Booking and chat updates stay here.',
                icon: Icons.notifications_active_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              Row(
                children: [
                  const Expanded(
                    child: Text('Latest updates', style: AppTextStyles.h2),
                  ),
                  TextButton(
                    onPressed: actionState.isLoading
                        ? null
                        : () => ref
                            .read(notificationActionProvider.notifier)
                            .markAllRead(),
                    child: const Text('Mark all read'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              notificationsState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading notifications...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(notificationsProvider),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No notifications yet',
                      subtitle:
                          'Booking and chat notifications will appear here.',
                    );
                  }
                  return Column(
                    children: response.items
                        .map(
                          (notification) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.md),
                            child: NotificationTile(
                              notification: notification,
                              onTap: notification.isRead
                                  ? null
                                  : () => ref
                                      .read(notificationActionProvider.notifier)
                                      .markRead(notification.id),
                              onDelete: () => ref
                                  .read(notificationActionProvider.notifier)
                                  .delete(notification.id),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: AppSizes.lg),
              CustomButton(
                label: 'Refresh notifications',
                icon: Icons.refresh,
                variant: CustomButtonVariant.outline,
                onPressed: () => ref.invalidate(notificationsProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
