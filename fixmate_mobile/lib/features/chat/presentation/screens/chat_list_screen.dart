import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_gradient_header.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_tile.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsState = ref.watch(chatsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: AppRoutes.customerHome),
        title: const Text('Messages'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(chatsProvider.future),
          child: ListView(
            padding: AppSizes.pagePadding,
            children: [
              const AppGradientHeader(
                title: 'Messages',
                subtitle: 'Chats appear after a booking is accepted.',
                icon: Icons.forum_outlined,
              ),
              const SizedBox(height: AppSizes.xl),
              const Text('Conversations', style: AppTextStyles.h2),
              const SizedBox(height: AppSizes.md),
              chatsState.when(
                loading: () =>
                    const LoadingWidget(message: 'Loading conversations...'),
                error: (error, stackTrace) => ErrorStateWidget(
                  error: error.toString(),
                  onRetry: () => ref.invalidate(chatsProvider),
                ),
                data: (response) {
                  if (response.items.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No conversations yet',
                      subtitle:
                          'Chats will appear after a booking is accepted.',
                    );
                  }
                  return Column(
                    children: response.items
                        .map(
                          (chat) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.md),
                            child: ChatTile(
                              chat: chat,
                              onTap: () =>
                                  context.push(AppRoutes.chatRoom(chat.id)),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
