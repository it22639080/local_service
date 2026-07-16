import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);

  final ChatRemoteDatasource _remote;

  @override
  Future<ChatListResponse> fetchChats() => _remote.fetchChats();

  @override
  Future<ChatModel> fetchChat(String chatId) => _remote.fetchChat(chatId);

  @override
  Future<MessageListResponse> fetchMessages(String chatId) =>
      _remote.fetchMessages(chatId);

  @override
  Future<MessageModel> sendMessage(String chatId, String text) =>
      _remote.sendMessage(chatId, text);

  @override
  Future<void> markRead(String chatId) => _remote.markRead(chatId);
}
