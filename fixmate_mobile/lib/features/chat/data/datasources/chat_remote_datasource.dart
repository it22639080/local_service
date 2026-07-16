import '../../../../core/network/dio_client.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRemoteDatasource {
  ChatRemoteDatasource(this._client);

  final DioClient _client;

  Future<ChatListResponse> fetchChats() async {
    final response = await _client.get<Map<String, dynamic>>('/chats');
    return ChatListResponse.fromJson(_unwrap(response.data));
  }

  Future<ChatModel> fetchChat(String chatId) async {
    final response = await _client.get<Map<String, dynamic>>('/chats/$chatId');
    return ChatModel.fromJson(_unwrap(response.data));
  }

  Future<MessageListResponse> fetchMessages(String chatId) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/chats/$chatId/messages',
      queryParameters: const {'limit': 50},
    );
    return MessageListResponse.fromJson(_unwrap(response.data));
  }

  Future<MessageModel> sendMessage(String chatId, String text) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/chats/$chatId/messages',
      data: {'messageType': 'text', 'messageText': text},
    );
    return MessageModel.fromJson(_unwrap(response.data));
  }

  Future<void> markRead(String chatId) async {
    await _client.patch<Map<String, dynamic>>('/chats/$chatId/read', data: {});
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
