class MessageModel {
  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.messageType,
    required this.isRead,
    required this.createdAt,
    this.messageText,
    this.mediaUrl,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String messageType;
  final String? messageText;
  final String? mediaUrl;
  final bool isRead;
  final DateTime createdAt;

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id']?.toString() ?? '',
      chatId: json['chatId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? 'FixMate user',
      senderRole: json['senderRole']?.toString() ?? '',
      messageType: json['messageType']?.toString() ?? 'text',
      messageText: json['messageText']?.toString(),
      mediaUrl: json['mediaUrl']?.toString(),
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class MessageListResponse {
  const MessageListResponse({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<MessageModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory MessageListResponse.fromJson(Map<String, dynamic> json) {
    final pagination = json['pagination'] as Map<String, dynamic>? ?? {};
    final items = json['items'];
    return MessageListResponse(
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(MessageModel.fromJson)
              .toList()
          : const [],
      page: _toInt(pagination['page'], fallback: 1),
      limit: _toInt(pagination['limit'], fallback: 20),
      total: _toInt(pagination['total']),
      totalPages: _toInt(pagination['totalPages']),
    );
  }

  static int _toInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
