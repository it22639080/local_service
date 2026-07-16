class ChatModel {
  const ChatModel({
    required this.id,
    required this.bookingId,
    required this.bookingTitle,
    required this.bookingStatus,
    required this.otherUserName,
    this.otherUserImage,
    this.lastMessage,
    this.lastMessageAt,
  });

  final String id;
  final String bookingId;
  final String bookingTitle;
  final String bookingStatus;
  final String otherUserName;
  final String? otherUserImage;
  final String? lastMessage;
  final DateTime? lastMessageAt;

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    final booking = json['booking'] as Map<String, dynamic>? ?? {};
    final otherUser = json['otherUser'] as Map<String, dynamic>? ?? {};
    return ChatModel(
      id: json['id']?.toString() ?? '',
      bookingId: json['bookingId']?.toString() ?? '',
      bookingTitle: booking['title']?.toString() ?? 'Service chat',
      bookingStatus: booking['status']?.toString() ?? '',
      otherUserName: otherUser['businessName']?.toString() ??
          otherUser['fullName']?.toString() ??
          'FixMate user',
      otherUserImage: otherUser['profileImage']?.toString(),
      lastMessage: json['lastMessage']?.toString(),
      lastMessageAt: DateTime.tryParse(json['lastMessageAt']?.toString() ?? ''),
    );
  }
}

class ChatListResponse {
  const ChatListResponse({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<ChatModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory ChatListResponse.fromJson(Map<String, dynamic> json) {
    final pagination = json['pagination'] as Map<String, dynamic>? ?? {};
    final items = json['items'];
    return ChatListResponse(
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(ChatModel.fromJson)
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
