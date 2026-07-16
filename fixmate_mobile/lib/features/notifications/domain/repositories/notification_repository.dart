import '../../data/models/notification_model.dart';

abstract class NotificationRepository {
  Future<NotificationListResponse> fetchNotifications();
  Future<NotificationModel> markRead(String id);
  Future<void> markAllRead();
  Future<void> delete(String id);
}
