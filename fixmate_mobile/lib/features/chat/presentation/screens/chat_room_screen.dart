import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input_bar.dart';
import '../widgets/typing_indicator.dart';

class ChatRoomScreen extends ConsumerWidget {
  const ChatRoomScreen({super.key, required this.chatId});

  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatState = ref.watch(chatDetailsProvider(chatId));
    final roomState = ref.watch(chatRoomProvider(chatId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.chats),
        title: chatState.maybeWhen(
          data: (chat) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(chat.otherUserName, style: AppTextStyles.h4),
              Text(
                chat.bookingTitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          orElse: () => const Text('Chat'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: roomState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading messages...'),
                error: (error, stackTrace) => Padding(
                  padding: AppSizes.pagePadding,
                  child: ErrorStateWidget(
                    error: error.toString(),
                    onRetry: () =>
                        ref.read(chatRoomProvider(chatId).notifier).refresh(),
                  ),
                ),
                data: (room) {
                  if (room.messages.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'Start the conversation',
                      subtitle: 'Say hello and coordinate the booking safely.',
                    );
                  }
                  return ListView(
                    padding: AppSizes.pagePadding,
                    reverse: false,
                    children: [
                      for (final message in room.messages)
                        MessageBubble(
                          message: message,
                          isMine: message.senderId == room.currentUserId,
                        ),
                      if (room.isTyping) const TypingIndicator(),
                    ],
                  );
                },
              ),
            ),
            MessageInputBar(
              onSend: (text) async =>
                  ref.read(chatRoomProvider(chatId).notifier).send(text),
              onTypingStart: () =>
                  ref.read(chatRoomProvider(chatId).notifier).typingStart(),
              onTypingStop: () =>
                  ref.read(chatRoomProvider(chatId).notifier).typingStop(),
            ),
          ],
        ),
      ),
    );
  }
}
