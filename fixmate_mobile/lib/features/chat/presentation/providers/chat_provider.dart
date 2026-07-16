import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/repositories/chat_repository.dart';
import 'chat_socket_provider.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(ChatRemoteDatasource(ref.watch(dioClientProvider)));
});

final chatsProvider = FutureProvider<ChatListResponse>((ref) {
  return ref.watch(chatRepositoryProvider).fetchChats();
});

final chatDetailsProvider = FutureProvider.family<ChatModel, String>((ref, id) {
  return ref.watch(chatRepositoryProvider).fetchChat(id);
});

final chatRoomProvider = StateNotifierProvider.autoDispose
    .family<ChatRoomController, AsyncValue<ChatRoomState>, String>((ref, id) {
  return ChatRoomController(ref, id)..load();
});

class ChatRoomState {
  const ChatRoomState({
    required this.messages,
    required this.currentUserId,
    this.isTyping = false,
  });

  final List<MessageModel> messages;
  final String currentUserId;
  final bool isTyping;

  ChatRoomState copyWith({
    List<MessageModel>? messages,
    String? currentUserId,
    bool? isTyping,
  }) {
    return ChatRoomState(
      messages: messages ?? this.messages,
      currentUserId: currentUserId ?? this.currentUserId,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

class ChatRoomController extends StateNotifier<AsyncValue<ChatRoomState>> {
  ChatRoomController(this._ref, this._chatId) : super(const AsyncLoading());

  final Ref _ref;
  final String _chatId;

  Future<void> load() async {
    try {
      final currentUserId = await SecureStorageService.getUserId() ?? '';
      final response =
          await _ref.read(chatRepositoryProvider).fetchMessages(_chatId);
      state = AsyncData(
        ChatRoomState(messages: response.items, currentUserId: currentUserId),
      );
      await _ref.read(chatRepositoryProvider).markRead(_chatId);
      try {
        await _connectSocket();
      } catch (_) {
        // Messages still work through the REST API when realtime is unavailable.
      }
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> refresh() => load();

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    try {
      final message =
          await _ref.read(chatRepositoryProvider).sendMessage(_chatId, trimmed);
      final value = state.valueOrNull;
      if (value?.messages.any((item) => item.id == message.id) ?? false) {
        return;
      }

      final currentUserId =
          value?.currentUserId ?? await SecureStorageService.getUserId() ?? '';
      final messages = value?.messages ?? const <MessageModel>[];
      state = AsyncData(
        ChatRoomState(
          messages: [...messages, message],
          currentUserId: currentUserId,
          isTyping: false,
        ),
      );
      _ref.invalidate(chatsProvider);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  void typingStart() {
    try {
      _ref.read(chatSocketDatasourceProvider).typingStart(_chatId);
    } catch (_) {}
  }

  void typingStop() {
    try {
      _ref.read(chatSocketDatasourceProvider).typingStop(_chatId);
    } catch (_) {}
  }

  Future<void> _connectSocket() async {
    final socket = _ref.read(chatSocketDatasourceProvider);
    await socket.connect(
      onMessage: _addMessage,
      onError: (_) {},
      onTyping: () => _setTyping(true),
      onStoppedTyping: () => _setTyping(false),
    );
    socket.joinChat(_chatId);
    socket.markRead(_chatId);
    _ref.onDispose(() => socket.leaveChat(_chatId));
  }

  void _addMessage(MessageModel message) {
    final value = state.valueOrNull;
    if (value == null || message.chatId != _chatId) return;
    if (value.messages.any((item) => item.id == message.id)) return;
    state = AsyncData(
      value.copyWith(messages: [...value.messages, message], isTyping: false),
    );
  }

  void _setTyping(bool isTyping) {
    final value = state.valueOrNull;
    if (value == null) return;
    state = AsyncData(value.copyWith(isTyping: isTyping));
  }
}
