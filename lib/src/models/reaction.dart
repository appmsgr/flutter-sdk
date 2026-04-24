import 'package:json_annotation/json_annotation.dart';

part 'reaction.g.dart';

/// Represents a message reaction
@JsonSerializable()
class Reaction {
  /// Unique reaction ID
  final String id;

  /// Message ID this reaction belongs to
  @JsonKey(name: 'message_id')
  final String messageId;

  /// User ID who added the reaction
  @JsonKey(name: 'user_id')
  final String userId;

  /// Username of the user who reacted
  final String? username;

  /// Emoji or reaction type
  final String emoji;

  /// Timestamp when reaction was created
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const Reaction({
    required this.id,
    required this.messageId,
    required this.userId,
    this.username,
    required this.emoji,
    required this.createdAt,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) =>
      _$ReactionFromJson(json);

  Map<String, dynamic> toJson() => _$ReactionToJson(this);

  Reaction copyWith({
    String? id,
    String? messageId,
    String? userId,
    String? username,
    String? emoji,
    DateTime? createdAt,
  }) {
    return Reaction(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      emoji: emoji ?? this.emoji,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Summary of reactions for a message
@JsonSerializable()
class ReactionSummary {
  /// Message ID
  @JsonKey(name: 'message_id')
  final String messageId;

  /// Total reaction count
  @JsonKey(name: 'total_count')
  final int totalCount;

  /// Breakdown by emoji
  final Map<String, int> reactions;

  /// User's reactions (if authenticated)
  @JsonKey(name: 'user_reactions')
  final List<String>? userReactions;

  const ReactionSummary({
    required this.messageId,
    required this.totalCount,
    required this.reactions,
    this.userReactions,
  });

  factory ReactionSummary.fromJson(Map<String, dynamic> json) =>
      _$ReactionSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ReactionSummaryToJson(this);
}
