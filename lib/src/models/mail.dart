import 'package:json_annotation/json_annotation.dart';

part 'mail.g.dart';

/// Mail attachment type
@JsonSerializable()
class MailAttachment {
  /// Attachment type (resource, item, troop, etc.)
  final String type;

  /// Attachment ID
  final String id;

  /// Attachment name/title
  final String name;

  /// Attachment amount/quantity
  final int? amount;

  /// Attachment icon URL
  final String? icon;

  /// Additional metadata
  final Map<String, dynamic>? metadata;

  const MailAttachment({
    required this.type,
    required this.id,
    required this.name,
    this.amount,
    this.icon,
    this.metadata,
  });

  factory MailAttachment.fromJson(Map<String, dynamic> json) =>
      _$MailAttachmentFromJson(json);

  Map<String, dynamic> toJson() => _$MailAttachmentToJson(this);
}

/// Represents a mail message
@JsonSerializable()
class Mail {
  /// Unique mail ID
  @JsonKey(name: 'mail_id')
  final String mailId;

  /// Tenant ID
  @JsonKey(name: 'tenant_id')
  final String tenantId;

  /// Server ID (for multi-server games)
  @JsonKey(name: 'server_id')
  final String? serverId;

  /// Sender ID
  @JsonKey(name: 'sender_id')
  final String senderId;

  /// Sender type (player, system, admin)
  @JsonKey(name: 'sender_type')
  final String senderType;

  /// Sender username
  @JsonKey(name: 'sender_username')
  final String? senderUsername;

  /// Sender display name
  @JsonKey(name: 'sender_display_name')
  final String? senderDisplayName;

  /// Mail subject/title
  final String subject;

  /// Mail body/content
  final String body;

  /// Original language code
  @JsonKey(name: 'original_language')
  final String originalLanguage;

  /// Translations map (language code -> translated body)
  final Map<String, String>? translations;

  /// Mail type (system, player, alliance, admin, reward, event, welcome, custom)
  @JsonKey(name: 'mail_type')
  final String mailType;

  /// Mail category (optional grouping)
  final String? category;

  /// Mail priority (low, normal, high, urgent)
  final String priority;

  /// Recipient type (player, alliance, server, broadcast)
  @JsonKey(name: 'recipient_type')
  final String recipientType;

  /// Icon URL
  final String? icon;

  /// Highlight color (hex)
  @JsonKey(name: 'highlight_color')
  final String? highlightColor;

  /// Expiration timestamp
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;

  /// Mail metadata
  final Map<String, dynamic>? metadata;

  /// Mail sent timestamp
  @JsonKey(name: 'sent_at')
  final DateTime sentAt;

  /// Mail created timestamp
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  /// Mail updated timestamp
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  /// Recipient status - whether mail is read
  @JsonKey(name: 'is_read')
  final bool isRead;

  /// Recipient status - when mail was read
  @JsonKey(name: 'read_at')
  final DateTime? readAt;

  /// Recipient status - whether mail is archived
  @JsonKey(name: 'is_archived')
  final bool isArchived;

  /// Recipient status - when mail was archived
  @JsonKey(name: 'archived_at')
  final DateTime? archivedAt;

  /// Recipient status - whether mail is deleted
  @JsonKey(name: 'is_deleted')
  final bool isDeleted;

  /// Recipient status - when mail was deleted
  @JsonKey(name: 'deleted_at')
  final DateTime? deletedAt;

  const Mail({
    required this.mailId,
    required this.tenantId,
    this.serverId,
    required this.senderId,
    required this.senderType,
    this.senderUsername,
    this.senderDisplayName,
    required this.subject,
    required this.body,
    required this.originalLanguage,
    this.translations,
    required this.mailType,
    this.category,
    required this.priority,
    required this.recipientType,
    this.icon,
    this.highlightColor,
    this.expiresAt,
    this.metadata,
    required this.sentAt,
    required this.createdAt,
    required this.updatedAt,
    required this.isRead,
    this.readAt,
    required this.isArchived,
    this.archivedAt,
    required this.isDeleted,
    this.deletedAt,
  });

  factory Mail.fromJson(Map<String, dynamic> json) => _$MailFromJson(json);

  Map<String, dynamic> toJson() => _$MailToJson(this);

  /// Get attachments from metadata
  List<MailAttachment> get attachments {
    if (metadata == null || !metadata!.containsKey('attachments')) {
      return [];
    }
    final attachmentsList = metadata!['attachments'] as List?;
    if (attachmentsList == null) return [];
    return attachmentsList
        .map((a) => MailAttachment.fromJson(a as Map<String, dynamic>))
        .toList();
  }

  /// Check if mail has attachments
  bool get hasAttachments => attachments.isNotEmpty;
}

/// Paginated mail response
@JsonSerializable()
class MailPage {
  /// List of mail items
  final List<Mail> mail;

  /// Total count of items
  final int total;

  /// Pagination cursor for next page
  final String? cursor;

  /// Whether there are more pages
  @JsonKey(name: 'has_more')
  final bool hasMore;

  const MailPage({
    required this.mail,
    required this.total,
    this.cursor,
    required this.hasMore,
  });

  factory MailPage.fromJson(Map<String, dynamic> json) =>
      _$MailPageFromJson(json);

  Map<String, dynamic> toJson() => _$MailPageToJson(this);
}

/// Unread count response
@JsonSerializable()
class UnreadCount {
  /// Number of unread mail items
  @JsonKey(name: 'unread_count')
  final int unreadCount;

  const UnreadCount({required this.unreadCount});

  factory UnreadCount.fromJson(Map<String, dynamic> json) =>
      _$UnreadCountFromJson(json);

  Map<String, dynamic> toJson() => _$UnreadCountToJson(this);
}

/// Claim attachments response
@JsonSerializable()
class ClaimAttachmentsResponse {
  /// Mail ID
  @JsonKey(name: 'mail_id')
  final String mailId;

  /// Tenant ID
  @JsonKey(name: 'tenant_id')
  final String tenantId;

  /// List of claimed attachments
  final List<MailAttachment> attachments;

  /// Recipient ID
  @JsonKey(name: 'recipient_id')
  final String recipientId;

  /// Player ID
  @JsonKey(name: 'player_id')
  final String playerId;

  /// Whether attachments were claimed
  @JsonKey(name: 'attachments_claimed')
  final bool attachmentsClaimed;

  /// When attachments were claimed
  @JsonKey(name: 'claimed_at')
  final DateTime? claimedAt;

  const ClaimAttachmentsResponse({
    required this.mailId,
    required this.tenantId,
    required this.attachments,
    required this.recipientId,
    required this.playerId,
    required this.attachmentsClaimed,
    this.claimedAt,
  });

  factory ClaimAttachmentsResponse.fromJson(Map<String, dynamic> json) =>
      _$ClaimAttachmentsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClaimAttachmentsResponseToJson(this);
}
