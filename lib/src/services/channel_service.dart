import '../models/channel.dart';
import 'base_service.dart';

/// Service for channel operations
class ChannelService extends BaseService {
  ChannelService({
    required super.baseUrl,
    required super.authToken,
    required super.authMode,
    required super.httpClient,
    required super.config,
  });

  /// Create a new channel
  Future<Channel> createChannel({
    required String name,
    String? description,
    String? type,
    Map<String, dynamic>? metadata,
    List<String>? memberIds,
  }) async {
    final response = await post(
      '/api/v1/channels',
      body: {
        'name': name,
        if (description != null) 'description': description,
        if (type != null) 'type': type,
        if (metadata != null) 'metadata': metadata,
        if (memberIds != null) 'member_ids': memberIds,
      },
    );

    return Channel.fromJson(response);
  }

  /// Get channel by ID
  Future<Channel> getChannel(String channelId) async {
    final response = await get('/api/v1/channels/$channelId');
    return Channel.fromJson(response);
  }

  /// List all channels
  Future<List<Channel>> listChannels({
    String? type,
    bool? isArchived,
  }) async {
    final response = await get(
      '/api/v1/channels',
      queryParams: {
        if (type != null) 'type': type,
        if (isArchived != null) 'is_archived': isArchived.toString(),
      },
    );

    final channels = response['channels'] as List;
    return channels.map((c) => Channel.fromJson(c)).toList();
  }

  /// Update channel
  Future<Channel> updateChannel({
    required String channelId,
    String? name,
    String? description,
    Map<String, dynamic>? metadata,
  }) async {
    final response = await put(
      '/api/v1/channels/$channelId',
      body: {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (metadata != null) 'metadata': metadata,
      },
    );

    return Channel.fromJson(response);
  }

  /// Archive a channel
  Future<Channel> archiveChannel(String channelId) async {
    final response = await post('/api/v1/channels/$channelId/archive');
    return Channel.fromJson(response);
  }

  /// Unarchive a channel
  Future<Channel> unarchiveChannel(String channelId) async {
    final response = await post('/api/v1/channels/$channelId/unarchive');
    return Channel.fromJson(response);
  }

  /// Delete channel
  Future<void> deleteChannel(String channelId) async {
    await delete('/api/v1/channels/$channelId');
  }

  /// Add member to channel
  Future<void> addMember({
    required String channelId,
    required String userId,
  }) async {
    await post(
      '/api/v1/channels/$channelId/members',
      body: {'user_id': userId},
    );
  }

  /// Remove member from channel
  Future<void> removeMember({
    required String channelId,
    required String userId,
  }) async {
    await delete('/api/v1/channels/$channelId/members/$userId');
  }

  /// Get channel members
  Future<List<Map<String, dynamic>>> getMembers(String channelId) async {
    final response = await get('/api/v1/channels/$channelId/members');
    return List<Map<String, dynamic>>.from(response['members'] ?? []);
  }
}
