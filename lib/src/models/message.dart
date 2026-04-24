/// Represents a chat message
class Message {
  /// Unique message ID
  final String? id;

  /// Channel ID where message was sent
  final String channelId;

  /// Sender's user ID (player_id in API)
  final String? senderId;

  /// Sender's username (player_username in API)
  final String? senderUsername;

  /// Message content/text
  final String content;

  /// Message type (text, image, etc.)
  final String? type;

  /// Message metadata
  final Map<String, dynamic>? metadata;

  /// ID of message being replied to
  final String? parentMessageId;

  /// Timestamp when message was created
  final DateTime createdAt;

  /// Timestamp when message was last updated
  final DateTime? updatedAt;

  /// Whether message is deleted
  final bool isDeleted;

  /// Whether message is edited
  final bool isEdited;

  /// Number of reactions
  final int? reactionCount;

  /// Reaction summary
  final Map<String, int>? reactionSummary;

  /// Full reaction list (reaction_id, message_id, player_id, emoji_id, etc.)
  final List<Map<String, dynamic>>? reactions;

  /// Parent message snapshot for replies
  final Message? replyTo;

  /// BCP-47 language code detected by AppMsgr (e.g. "ko", "es")
  final String? originalLanguage;

  const Message({
    this.id,
    required this.channelId,
    this.senderId,
    this.senderUsername,
    required this.content,
    this.type,
    this.metadata,
    this.parentMessageId,
    required this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
    this.isEdited = false,
    this.reactionCount,
    this.reactionSummary,
    this.reactions,
    this.replyTo,
    this.originalLanguage,
  });

  /// Custom fromJson to handle API response format with player_id, player_username, message_id
  factory Message.fromJson(Map<String, dynamic> json) {
    // Handle both message_id and id
    final id = json['message_id'] as String? ?? json['id'] as String?;

    // Handle both player_id and sender_id
    final senderId = json['player_id'] as String? ?? json['sender_id'] as String?;

    // Handle both player_username and sender_username
    final senderUsername = json['player_username'] as String? ?? json['sender_username'] as String?;

    // Handle both message_type and type
    final type = json['message_type'] as String? ?? json['type'] as String?;

    // Parse timestamps
    final createdAt = json['sent_at'] != null
        ? DateTime.parse(json['sent_at'] as String)
        : json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now();

    final updatedAt = json['updated_at'] != null
        ? DateTime.parse(json['updated_at'] as String)
        : null;

    return Message(
      id: id,
      channelId: json['channel_id'] as String? ?? '',
      senderId: senderId,
      senderUsername: senderUsername,
      content: json['content'] as String,
      type: type,
      metadata: json['metadata'] as Map<String, dynamic>?,
      parentMessageId: json['parent_message_id'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isDeleted: json['is_deleted'] as bool? ?? false,
      isEdited: json['is_edited'] as bool? ?? false,
      reactionCount: json['reaction_count'] as int?,
      reactionSummary: json['reaction_summary'] != null
          ? Map<String, int>.from(json['reaction_summary'] as Map)
          : null,
      reactions: (json['reactions'] as List<dynamic>?)
          ?.map((r) => Map<String, dynamic>.from(r as Map))
          .toList(),
      replyTo: json['reply_to'] != null
          ? Message.fromJson(json['reply_to'] as Map<String, dynamic>)
          : null,
      originalLanguage: json['original_language'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'channel_id': channelId,
    'sender_id': senderId,
    'sender_username': senderUsername,
    'content': content,
    'type': type,
    'metadata': metadata,
    'parent_message_id': parentMessageId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'is_deleted': isDeleted,
    'is_edited': isEdited,
    'reaction_count': reactionCount,
    'reaction_summary': reactionSummary,
    'reactions': reactions,
    'reply_to': replyTo?.toJson(),
    'original_language': originalLanguage,
  };

  Message copyWith({
    String? id,
    String? channelId,
    String? senderId,
    String? senderUsername,
    String? content,
    String? type,
    Map<String, dynamic>? metadata,
    String? parentMessageId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isEdited,
    int? reactionCount,
    Map<String, int>? reactionSummary,
    List<Map<String, dynamic>>? reactions,
    Message? replyTo,
    String? originalLanguage,
  }) {
    return Message(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      senderId: senderId ?? this.senderId,
      senderUsername: senderUsername ?? this.senderUsername,
      content: content ?? this.content,
      type: type ?? this.type,
      metadata: metadata ?? this.metadata,
      parentMessageId: parentMessageId ?? this.parentMessageId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isEdited: isEdited ?? this.isEdited,
      reactionCount: reactionCount ?? this.reactionCount,
      reactionSummary: reactionSummary ?? this.reactionSummary,
      reactions: reactions ?? this.reactions,
      replyTo: replyTo ?? this.replyTo,
      originalLanguage: originalLanguage ?? this.originalLanguage,
    );
  }
}

/// Paginated message response
class MessagePage {
  /// List of messages
  final List<Message> messages;

  /// Pagination metadata
  final MessagePageInfo pageInfo;

  const MessagePage({
    required this.messages,
    required this.pageInfo,
  });

  /// Custom fromJson to handle both API response formats:
  /// - Direct format: {messages: [], hasMore: bool, nextCursor?: string}
  /// - Nested format: {messages: [], pageInfo: {has_next_page: bool, next_cursor?: string}}
  factory MessagePage.fromJson(Map<String, dynamic> json) {
    final messages = (json['messages'] as List<dynamic>?)
        ?.map((m) => Message.fromJson(m as Map<String, dynamic>))
        .toList() ?? [];

    // Handle direct format (API response)
    if (json.containsKey('hasMore')) {
      return MessagePage(
        messages: messages,
        pageInfo: MessagePageInfo(
          hasNextPage: json['hasMore'] as bool? ?? false,
          nextCursor: json['nextCursor'] as String?,
          totalCount: json['totalCount'] as int?,
        ),
      );
    }

    // Handle nested format (SDK expected)
    final pageInfoJson = json['pageInfo'] as Map<String, dynamic>?;
    if (pageInfoJson != null) {
      return MessagePage(
        messages: messages,
        pageInfo: MessagePageInfo.fromJson(pageInfoJson),
      );
    }

    // Fallback for empty/malformed responses
    return MessagePage(
      messages: messages,
      pageInfo: const MessagePageInfo(hasNextPage: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'messages': messages.map((m) => m.toJson()).toList(),
    'pageInfo': pageInfo.toJson(),
  };
}

/// Pagination information for cursor-based pagination
class MessagePageInfo {
  /// Whether there are more pages
  final bool hasNextPage;

  /// Cursor for next page
  final String? nextCursor;

  /// Total count (if available)
  final int? totalCount;

  const MessagePageInfo({
    required this.hasNextPage,
    this.nextCursor,
    this.totalCount,
  });

  factory MessagePageInfo.fromJson(Map<String, dynamic> json) {
    return MessagePageInfo(
      hasNextPage: json['has_next_page'] as bool? ?? json['hasNextPage'] as bool? ?? false,
      nextCursor: json['next_cursor'] as String? ?? json['nextCursor'] as String?,
      totalCount: json['total_count'] as int? ?? json['totalCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
    'has_next_page': hasNextPage,
    'next_cursor': nextCursor,
    'total_count': totalCount,
  };
}
