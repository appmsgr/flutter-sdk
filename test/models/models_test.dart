import 'package:flutter_test/flutter_test.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

void main() {
  group('Message', () {
    test('fromJson creates valid Message instance', () {
      final json = {
        'id': 'msg-123',
        'channel_id': 'channel-456',
        'sender_id': 'user-789',
        'sender_username': 'TestUser',
        'content': 'Hello World',
        'type': 'text',
        'created_at': '2025-11-07T10:00:00Z',
        'updated_at': '2025-11-07T10:00:00Z',
        'is_deleted': false,
        'is_edited': false,
      };

      final message = Message.fromJson(json);

      expect(message.id, 'msg-123');
      expect(message.channelId, 'channel-456');
      expect(message.senderId, 'user-789');
      expect(message.senderUsername, 'TestUser');
      expect(message.content, 'Hello World');
      expect(message.type, 'text');
      expect(message.isDeleted, false);
      expect(message.isEdited, false);
    });

    test('toJson creates valid JSON', () {
      final message = Message(
        id: 'msg-123',
        channelId: 'channel-456',
        senderId: 'user-789',
        senderUsername: 'TestUser',
        content: 'Hello World',
        createdAt: DateTime.parse('2025-11-07T10:00:00Z'),
        isDeleted: false,
        isEdited: false,
      );

      final json = message.toJson();

      expect(json['id'], 'msg-123');
      expect(json['channel_id'], 'channel-456');
      expect(json['sender_id'], 'user-789');
      expect(json['content'], 'Hello World');
    });

    test('copyWith creates new instance with updated values', () {
      final message = Message(
        id: 'msg-123',
        channelId: 'channel-456',
        senderId: 'user-789',
        content: 'Original',
        createdAt: DateTime.now(),
        isDeleted: false,
        isEdited: false,
      );

      final updated = message.copyWith(content: 'Updated');

      expect(updated.content, 'Updated');
      expect(updated.id, 'msg-123'); // Unchanged
      expect(updated.channelId, 'channel-456'); // Unchanged
    });
  });

  group('Channel', () {
    test('fromJson creates valid Channel instance', () {
      final json = {
        'id': 'channel-123',
        'name': 'Test Channel',
        'description': 'A test channel',
        'type': 'group',
        'owner_id': 'user-456',
        'is_archived': false,
        'created_at': '2025-11-07T10:00:00Z',
        'updated_at': '2025-11-07T10:00:00Z',
        'member_count': 10,
      };

      final channel = Channel.fromJson(json);

      expect(channel.id, 'channel-123');
      expect(channel.name, 'Test Channel');
      expect(channel.description, 'A test channel');
      expect(channel.type, 'group');
      expect(channel.ownerId, 'user-456');
      expect(channel.isArchived, false);
      expect(channel.memberCount, 10);
    });

    test('toJson creates valid JSON', () {
      final channel = Channel(
        id: 'channel-123',
        name: 'Test Channel',
        description: 'A test channel',
        type: 'group',
        ownerId: 'user-456',
        isArchived: false,
        createdAt: DateTime.parse('2025-11-07T10:00:00Z'),
        updatedAt: DateTime.parse('2025-11-07T10:00:00Z'),
        memberCount: 10,
      );

      final json = channel.toJson();

      expect(json['id'], 'channel-123');
      expect(json['name'], 'Test Channel');
      expect(json['type'], 'group');
    });
  });

  group('MessagePage', () {
    test('fromJson creates valid MessagePage instance', () {
      final json = {
        'messages': [
          {
            'id': 'msg-1',
            'channel_id': 'channel-456',
            'sender_id': 'user-1',
            'content': 'Message 1',
            'created_at': '2025-11-07T10:00:00Z',
            'is_deleted': false,
            'is_edited': false,
          },
          {
            'id': 'msg-2',
            'channel_id': 'channel-456',
            'sender_id': 'user-2',
            'content': 'Message 2',
            'created_at': '2025-11-07T09:00:00Z',
            'is_deleted': false,
            'is_edited': false,
          },
        ],
        'pageInfo': {
          'has_next_page': true,
          'next_cursor': 'cursor-123',
          'total_count': 100,
        },
      };

      final page = MessagePage.fromJson(json);

      expect(page.messages.length, 2);
      expect(page.messages[0].id, 'msg-1');
      expect(page.messages[1].id, 'msg-2');
      expect(page.pageInfo.hasNextPage, true);
      expect(page.pageInfo.nextCursor, 'cursor-123');
      expect(page.pageInfo.totalCount, 100);
    });
  });

  group('Reaction', () {
    test('fromJson creates valid Reaction instance', () {
      final json = {
        'id': 'reaction-123',
        'message_id': 'msg-456',
        'user_id': 'user-789',
        'username': 'TestUser',
        'emoji': '👍',
        'created_at': '2025-11-07T10:00:00Z',
      };

      final reaction = Reaction.fromJson(json);

      expect(reaction.id, 'reaction-123');
      expect(reaction.messageId, 'msg-456');
      expect(reaction.userId, 'user-789');
      expect(reaction.username, 'TestUser');
      expect(reaction.emoji, '👍');
    });

    test('toJson creates valid JSON', () {
      final reaction = Reaction(
        id: 'reaction-123',
        messageId: 'msg-456',
        userId: 'user-789',
        username: 'TestUser',
        emoji: '👍',
        createdAt: DateTime.parse('2025-11-07T10:00:00Z'),
      );

      final json = reaction.toJson();

      expect(json['id'], 'reaction-123');
      expect(json['message_id'], 'msg-456');
      expect(json['emoji'], '👍');
    });
  });
}
