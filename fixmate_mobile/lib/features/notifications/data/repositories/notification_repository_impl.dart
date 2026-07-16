import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._remote);

  final NotificationRemoteDatasource _remote;

  @override
  Future<NotificationListResponse> fetchNotifications() =>
      _remote.fetchNotifications();

  @override
  Future<NotificationModel> markRead(String id) => _remote.markRead(id);

  @override
  Future<void> markAllRead() => _remote.markAllRead();

  @override
  Future<void> delete(String id) => _remote.delete(id);
}
