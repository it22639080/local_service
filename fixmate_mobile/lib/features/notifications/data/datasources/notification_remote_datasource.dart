import '../../../../core/network/dio_client.dart';
import '../models/notification_model.dart';

class NotificationRemoteDatasource {
  NotificationRemoteDatasource(this._client);

  final DioClient _client;

  Future<NotificationListResponse> fetchNotifications() async {
    final response = await _client.get<Map<String, dynamic>>('/notifications');
    return NotificationListResponse.fromJson(_unwrap(response.data));
  }

  Future<void> savePushToken({
    required String token,
    required String platform,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/notifications/push-token',
      data: {'token': token, 'platform': platform},
    );
  }

  Future<NotificationModel> markRead(String id) async {
    final response =
        await _client.patch<Map<String, dynamic>>('/notifications/$id/read');
    return NotificationModel.fromJson(_unwrap(response.data));
  }

  Future<void> markAllRead() async {
    await _client.patch<Map<String, dynamic>>('/notifications/read-all');
  }

  Future<void> delete(String id) async {
    await _client.delete<Map<String, dynamic>>('/notifications/$id');
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
