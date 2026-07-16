import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';

abstract class ChatRepository {
  Future<ChatListResponse> fetchChats();
  Future<ChatModel> fetchChat(String chatId);
  Future<MessageListResponse> fetchMessages(String chatId);
  Future<MessageModel> sendMessage(String chatId, String text);
  Future<void> markRead(String chatId);
}
