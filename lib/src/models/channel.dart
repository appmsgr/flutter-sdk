import 'package:json_annotation/json_annotation.dart';

part 'channel.g.dart';

/// Represents a chat channel
@JsonSerializable()
class Channel {
  /// Unique channel ID
  final String id;

  /// Channel name
  final String name;

  /// Channel description
  final String? description;

  /// Channel type (direct, group, public, etc.)
  final String? type;

  /// Channel metadata
  final Map<String, dynamic>? metadata;

  /// Channel owner/creator ID
  @JsonKey(name: 'owner_id')
  final String? ownerId;

  /// Whether channel is archived
  @JsonKey(name: 'is_archived')
  final bool isArchived;

  /// Timestamp when channel was created
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  /// Timestamp when channel was last updated
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  /// Last message timestamp
  @JsonKey(name: 'last_message_at')
  final DateTime? lastMessageAt;

  /// Number of members
  @JsonKey(name: 'member_count')
  final int? memberCount;

  const Channel({
    required this.id,
    required this.name,
    this.description,
    this.type,
    this.metadata,
    this.ownerId,
    this.isArchived = false,
    required this.createdAt,
    this.updatedAt,
    this.lastMessageAt,
    this.memberCount,
  });

  factory Channel.fromJson(Map<String, dynamic> json) =>
      _$ChannelFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelToJson(this);

  Channel copyWith({
    String? id,
    String? name,
    String? description,
    String? type,
    Map<String, dynamic>? metadata,
    String? ownerId,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastMessageAt,
    int? memberCount,
  }) {
    return Channel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      metadata: metadata ?? this.metadata,
      ownerId: ownerId ?? this.ownerId,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      memberCount: memberCount ?? this.memberCount,
    );
  }
}
