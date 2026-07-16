import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/message_model.dart';

class ChatSocketDatasource {
  io.Socket? _socket;

  Future<void> connect({
    required void Function(MessageModel message) onMessage,
    required void Function(String message) onError,
    void Function()? onTyping,
    void Function()? onStoppedTyping,
  }) async {
    final token = await SecureStorageService.getAccessToken();
    if (token == null || token.isEmpty) return;

    _socket?.dispose();
    _socket = io.io(
      _socketBaseUrl(),
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableReconnection()
          .disableAutoConnect()
          .build(),
    );

    _socket!
      ..on('new_message', (data) {
        if (data is Map<String, dynamic>) {
          onMessage(MessageModel.fromJson(data));
        } else if (data is Map) {
          onMessage(MessageModel.fromJson(Map<String, dynamic>.from(data)));
        }
      })
      ..on('chat_error', (data) {
        onError(data is Map
            ? data['message']?.toString() ?? 'Chat error'
            : 'Chat error');
      })
      ..on('user_typing', (_) => onTyping?.call())
      ..on('user_stopped_typing', (_) => onStoppedTyping?.call())
      ..connect();
  }

  void joinChat(String chatId) =>
      _socket?.emit('join_chat', {'chatId': chatId});

  void leaveChat(String chatId) =>
      _socket?.emit('leave_chat', {'chatId': chatId});

  void sendMessage(String chatId, String text) {
    _socket?.emit('send_message', {
      'chatId': chatId,
      'messageType': 'text',
      'messageText': text,
    });
  }

  void typingStart(String chatId) =>
      _socket?.emit('typing_start', {'chatId': chatId});

  void typingStop(String chatId) =>
      _socket?.emit('typing_stop', {'chatId': chatId});

  void markRead(String chatId) =>
      _socket?.emit('mark_read', {'chatId': chatId});

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }

  String _socketBaseUrl() {
    final apiUrl = Uri.parse(AppConfig.apiBaseUrl);
    final base = apiUrl.replace(path: '', query: '');
    return '${base.toString().replaceFirst(RegExp(r'/$'), '')}/chat';
  }
}
