import 'package:json_annotation/json_annotation.dart';

part 'queued_message.g.dart';

/// Status of a queued message
enum QueuedMessageStatus {
  pending,
  sending,
  sent,
  failed,
}

/// A message queued for sending when offline
@JsonSerializable()
class QueuedMessage {
  /// Unique identifier for the queued message
  final String id;

  /// Channel ID to send the message to
  @JsonKey(name: 'channel_id')
  final String channelId;

  /// User ID sending the message
  @JsonKey(name: 'user_id')
  final String userId;

  /// Username of the sender
  final String username;

  /// Message content
  final String content;

  /// Optional parent message ID for threading
  @JsonKey(name: 'parent_id')
  final String? parentId;

  /// Current status of the queued message
  final QueuedMessageStatus status;

  /// Timestamp when the message was queued
  @JsonKey(name: 'queued_at')
  final DateTime queuedAt;

  /// Number of send attempts
  final int attempts;

  /// Last error message if failed
  final String? error;

  const QueuedMessage({
    required this.id,
    required this.channelId,
    required this.userId,
    required this.username,
    required this.content,
    this.parentId,
    required this.status,
    required this.queuedAt,
    this.attempts = 0,
    this.error,
  });

  factory QueuedMessage.fromJson(Map<String, dynamic> json) =>
      _$QueuedMessageFromJson(json);

  Map<String, dynamic> toJson() => _$QueuedMessageToJson(this);

  QueuedMessage copyWith({
    String? id,
    String? channelId,
    String? userId,
    String? username,
    String? content,
    String? parentId,
    QueuedMessageStatus? status,
    DateTime? queuedAt,
    int? attempts,
    String? error,
  }) {
    return QueuedMessage(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      content: content ?? this.content,
      parentId: parentId ?? this.parentId,
      status: status ?? this.status,
      queuedAt: queuedAt ?? this.queuedAt,
      attempts: attempts ?? this.attempts,
      error: error ?? this.error,
    );
  }
}
