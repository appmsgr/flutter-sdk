import 'package:flutter_test/flutter_test.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

void main() {
  group('QueuedMessage', () {
    test('fromJson creates valid QueuedMessage instance', () {
      final json = {
        'id': 'queued-123',
        'channel_id': 'channel-456',
        'user_id': 'user-789',
        'username': 'TestUser',
        'content': 'Queued message',
        'status': 'pending',
        'queued_at': '2025-11-07T10:00:00Z',
        'attempts': 0,
      };

      final queued = QueuedMessage.fromJson(json);

      expect(queued.id, 'queued-123');
      expect(queued.channelId, 'channel-456');
      expect(queued.userId, 'user-789');
      expect(queued.username, 'TestUser');
      expect(queued.content, 'Queued message');
      expect(queued.status, QueuedMessageStatus.pending);
      expect(queued.attempts, 0);
    });

    test('toJson creates valid JSON', () {
      final queued = QueuedMessage(
        id: 'queued-123',
        channelId: 'channel-456',
        userId: 'user-789',
        username: 'TestUser',
        content: 'Queued message',
        status: QueuedMessageStatus.pending,
        queuedAt: DateTime.parse('2025-11-07T10:00:00Z'),
        attempts: 0,
      );

      final json = queued.toJson();

      expect(json['id'], 'queued-123');
      expect(json['channel_id'], 'channel-456');
      expect(json['content'], 'Queued message');
      expect(json['attempts'], 0);
    });

    test('copyWith creates new instance with updated values', () {
      final queued = QueuedMessage(
        id: 'queued-123',
        channelId: 'channel-456',
        userId: 'user-789',
        username: 'TestUser',
        content: 'Original',
        status: QueuedMessageStatus.pending,
        queuedAt: DateTime.now(),
        attempts: 0,
      );

      final updated = queued.copyWith(
        status: QueuedMessageStatus.sending,
        attempts: 1,
      );

      expect(updated.status, QueuedMessageStatus.sending);
      expect(updated.attempts, 1);
      expect(updated.content, 'Original'); // Unchanged
    });

    test('supports all status types', () {
      final statuses = [
        QueuedMessageStatus.pending,
        QueuedMessageStatus.sending,
        QueuedMessageStatus.sent,
        QueuedMessageStatus.failed,
      ];

      for (final status in statuses) {
        final queued = QueuedMessage(
          id: 'test',
          channelId: 'channel',
          userId: 'user',
          username: 'username',
          content: 'content',
          status: status,
          queuedAt: DateTime.now(),
        );

        expect(queued.status, status);
      }
    });
  });

  group('QueueStatus', () {
    test('creates valid status instance', () {
      final status = QueueStatus(
        pendingCount: 5,
        failedCount: 2,
        totalCount: 7,
      );

      expect(status.pendingCount, 5);
      expect(status.failedCount, 2);
      expect(status.totalCount, 7);
    });

    test('toString provides useful information', () {
      final status = QueueStatus(
        pendingCount: 5,
        failedCount: 2,
        totalCount: 7,
      );

      final str = status.toString();
      expect(str, contains('pending: 5'));
      expect(str, contains('failed: 2'));
      expect(str, contains('total: 7'));
    });
  });
}
