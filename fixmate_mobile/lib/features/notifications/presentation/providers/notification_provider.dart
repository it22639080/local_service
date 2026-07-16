import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/notification_remote_datasource.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../domain/repositories/notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl(
    NotificationRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final notificationsProvider = FutureProvider<NotificationListResponse>((ref) {
  return ref.watch(notificationRepositoryProvider).fetchNotifications();
});

final notificationActionProvider =
    StateNotifierProvider<NotificationActionController, AsyncValue<void>>(
  (ref) => NotificationActionController(ref),
);

class NotificationActionController extends StateNotifier<AsyncValue<void>> {
  NotificationActionController(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<void> markRead(String id) async {
    await _run(() async {
      await _ref.read(notificationRepositoryProvider).markRead(id);
    });
  }

  Future<void> markAllRead() async {
    await _run(() => _ref.read(notificationRepositoryProvider).markAllRead());
  }

  Future<void> delete(String id) async {
    await _run(() => _ref.read(notificationRepositoryProvider).delete(id));
  }

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      _ref.invalidate(notificationsProvider);
      state = const AsyncData(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
