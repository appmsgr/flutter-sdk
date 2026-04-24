import '../models/message.dart';
import 'base_service.dart';

/// Service for message operations
class MessageService extends BaseService {
  MessageService({
    required super.baseUrl,
    required super.authToken,
    required super.authMode,
    required super.httpClient,
    required super.config,
  });

  /// Send a new message
  Future<Message> sendMessage({
    required String channelId,
    required String content,
    String? type,
    Map<String, dynamic>? metadata,
    String? parentMessageId,
  }) async {
    final response = await post(
      '/api/v1/channels/$channelId/messages',
      body: {
        'content': content,
        if (type != null) 'type': type,
        if (metadata != null) 'metadata': metadata,
        if (parentMessageId != null) 'parent_message_id': parentMessageId,
      },
    );

    final messageData = response['message'];
    if (messageData is! Map<String, dynamic>) {
      throw StateError(
        'Unexpected sendMessage response shape: missing "message" object',
      );
    }
    return Message.fromJson(messageData);
  }

  /// Get message by ID
  Future<Message> getMessage(String messageId) async {
    final response = await get('/api/v1/messages/$messageId');
    return Message.fromJson(response);
  }

  /// Get messages in a channel with pagination
  Future<MessagePage> getMessages({
    required String channelId,
    int limit = 50,
    String? cursor,
    String? sortOrder = 'desc',
  }) async {
    final response = await get(
      '/api/v1/channels/$channelId/messages',
      queryParams: {
        'limit': limit.toString(),
        if (cursor != null) 'cursor': cursor,
        if (sortOrder != null) 'sort_order': sortOrder,
      },
    );

    return MessagePage.fromJson(response);
  }

  /// Get thread messages (replies to a message)
  Future<MessagePage> getThread({
    required String messageId,
    int limit = 50,
    String? cursor,
  }) async {
    final response = await get(
      '/api/v1/messages/$messageId/thread',
      queryParams: {
        'limit': limit.toString(),
        if (cursor != null) 'cursor': cursor,
      },
    );

    return MessagePage.fromJson(response);
  }

  /// Update a message
  Future<Message> updateMessage({
    required String messageId,
    String? content,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await put(
      '/api/v1/messages/$messageId',
      body: {
        if (content != null) 'content': content,
        if (metadata != null) 'metadata': metadata,
      },
    );

    return Message.fromJson(response);
  }

  /// Delete a message (soft delete)
  Future<void> deleteMessage(String messageId) async {
    await delete('/api/v1/messages/$messageId');
  }

  /// Search messages in a channel
  Future<MessagePage> searchMessages({
    required String channelId,
    required String query,
    int limit = 50,
    String? cursor,
  }) async {
    final response = await get(
      '/api/v1/channels/$channelId/messages/search',
      queryParams: {
        'q': query,
        'limit': limit.toString(),
        if (cursor != null) 'cursor': cursor,
      },
    );

    return MessagePage.fromJson(response);
  }

  /// Mark messages as read
  Future<void> markAsRead({
    required String channelId,
    required String messageId,
  }) async {
    await post(
      '/api/v1/channels/$channelId/messages/$messageId/read',
    );
  }
}
