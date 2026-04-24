import '../models/reaction.dart';
import 'base_service.dart';

/// Service for reaction operations
class ReactionService extends BaseService {
  ReactionService({
    required super.baseUrl,
    required super.authToken,
    required super.authMode,
    required super.httpClient,
    required super.config,
  });

  /// Add a reaction to a message
  /// [messageId] - The ID of the message to react to
  /// [emoji] - The emoji character (e.g., "❤️", "👍", "😂")
  /// [emojiPlatform] - Platform identifier (defaults to 'unicode')
  Future<Reaction> addReaction({
    required String messageId,
    required String emoji,
    String? emojiPlatform,
  }) async {
    final response = await post(
      '/api/v1/messages/$messageId/reactions',
      body: {
        'emoji_id': emoji,
        'emoji_platform': emojiPlatform ?? 'unicode',
      },
    );

    return Reaction.fromJson(response);
  }

  /// Remove a reaction from a message
  /// Use the reactionId returned from addReaction() or getReactions()
  Future<void> removeReaction({
    required String reactionId,
  }) async {
    await delete('/api/v1/reactions/$reactionId');
  }

  /// Get all reactions for a message
  Future<List<Reaction>> getReactions(String messageId) async {
    final response = await get('/api/v1/messages/$messageId/reactions');
    final reactions = response['reactions'] as List;
    return reactions.map((r) => Reaction.fromJson(r)).toList();
  }

  /// Get reaction summary for a message
  Future<ReactionSummary> getReactionSummary(String messageId) async {
    final response = await get('/api/v1/messages/$messageId/reactions/summary');
    return ReactionSummary.fromJson(response);
  }

  /// Get users who reacted with specific emoji
  Future<List<Map<String, dynamic>>> getReactionUsers({
    required String messageId,
    required String emoji,
  }) async {
    // Emoji values can contain characters that are unsafe in a URL path
    // segment (ZWJ sequences, combining marks, or an attacker-supplied "/").
    final encodedEmoji = Uri.encodeComponent(emoji);
    final response = await get(
      '/api/v1/messages/$messageId/reactions/$encodedEmoji/users',
    );
    return List<Map<String, dynamic>>.from(response['users'] ?? []);
  }
}
