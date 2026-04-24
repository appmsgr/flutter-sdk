import '../models/mail.dart';
import 'base_service.dart';

/// Service for mail operations
class MailService extends BaseService {
  MailService({
    required super.baseUrl,
    required super.authToken,
    required super.authMode,
    required super.httpClient,
    required super.config,
  });

  /// Send new mail
  Future<Mail> sendMail({
    required String tenantId,
    String? serverId,
    required String senderId,
    String senderType = 'player',
    String? senderUsername,
    String? senderDisplayName,
    required String subject,
    required String body,
    String originalLanguage = 'en',
    Map<String, String>? translations,
    String mailType = 'player',
    String? category,
    String priority = 'normal',
    required String recipientType,
    required List<String> recipientIds,
    bool allowComments = false,
    bool allowReactions = false,
    String? icon,
    String? highlightColor,
    DateTime? expiresAt,
    Map<String, dynamic>? metadata,
    List<String>? webhookTriggers,
  }) async {
    final response = await post(
      '/api/v1/tenants/$tenantId/mail',
      body: {
        if (serverId != null) 'server_id': serverId,
        'sender_id': senderId,
        'sender_type': senderType,
        if (senderUsername != null) 'sender_username': senderUsername,
        if (senderDisplayName != null)
          'sender_display_name': senderDisplayName,
        'subject': subject,
        'body': body,
        'original_language': originalLanguage,
        if (translations != null) 'translations': translations,
        'mail_type': mailType,
        if (category != null) 'category': category,
        'priority': priority,
        'recipient_type': recipientType,
        'recipient_ids': recipientIds,
        'allow_comments': allowComments,
        'allow_reactions': allowReactions,
        if (icon != null) 'icon': icon,
        if (highlightColor != null) 'highlight_color': highlightColor,
        if (expiresAt != null) 'expires_at': expiresAt.toIso8601String(),
        if (metadata != null) 'metadata': metadata,
        if (webhookTriggers != null) 'webhook_triggers': webhookTriggers,
      },
    );

    return Mail.fromJson(response);
  }

  /// Get inbox with pagination
  Future<MailPage> getInbox({
    required String tenantId,
    required String playerId,
    String? serverId,
    int limit = 50,
    int offset = 0,
    String sortBy = 'sent_at',
    String sortOrder = 'desc',
    List<String>? mailTypes,
    bool unreadOnly = false,
    bool includeArchived = false,
  }) async {
    final response = await get(
      '/api/v1/tenants/$tenantId/mail',
      queryParams: {
        'player_id': playerId,
        if (serverId != null) 'server_id': serverId,
        'limit': limit.toString(),
        'offset': offset.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
        if (mailTypes != null) 'mail_types': mailTypes.join(','),
        'unread_only': unreadOnly.toString(),
        'include_archived': includeArchived.toString(),
      },
    );

    return MailPage.fromJson(response);
  }

  /// Get mail by ID
  Future<Mail> getMailById({
    required String mailId,
    required String playerId,
  }) async {
    final response = await get(
      '/api/v1/mail/$mailId',
      queryParams: {
        'player_id': playerId,
      },
    );

    return Mail.fromJson(response);
  }

  /// Mark mail as read
  Future<Mail> markAsRead({
    required String mailId,
    required String playerId,
  }) async {
    final response = await patch(
      '/api/v1/mail/$mailId/read',
      body: {
        'player_id': playerId,
      },
    );

    return Mail.fromJson(response);
  }

  /// Delete mail
  Future<void> deleteMail({
    required String mailId,
    required String playerId,
  }) async {
    await delete(
      '/api/v1/mail/$mailId',
      queryParams: {'player_id': playerId},
    );
  }

  /// Get unread count
  Future<UnreadCount> getUnreadCount({
    required String tenantId,
    required String playerId,
    String? serverId,
  }) async {
    final response = await get(
      '/api/v1/tenants/$tenantId/mail/unread-count',
      queryParams: {
        'player_id': playerId,
        if (serverId != null) 'server_id': serverId,
      },
    );

    return UnreadCount.fromJson(response);
  }

  /// Claim mail attachments
  Future<ClaimAttachmentsResponse> claimAttachments({
    required String mailId,
    required String playerId,
  }) async {
    final response = await post(
      '/api/v1/mail/$mailId/attachments/claim',
      body: {
        'player_id': playerId,
      },
    );

    return ClaimAttachmentsResponse.fromJson(response);
  }
}
