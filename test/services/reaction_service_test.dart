import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

import 'message_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late MockClient mockClient;
  late ReactionService reactionService;
  const authToken = 'test-auth-token';
  const baseUrl = 'https://api.test.com';

  setUp(() {
    mockClient = MockClient();
    reactionService = ReactionService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: AuthMode.apiKey,
      httpClient: mockClient,
      config: AppMsgrConfig(),
    );
  });

  group('ReactionService', () {
    test('addReaction returns Reaction on success', () async {
      final responseBody = '''
      {
        "id": "reaction-123",
        "message_id": "msg-456",
        "user_id": "user-789",
        "username": "TestUser",
        "emoji": ":thumbsup:",
        "created_at": "2025-11-07T10:00:00Z"
      }
      ''';

      when(mockClient.post(
        argThat(anything),
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await reactionService.addReaction(
        messageId: 'msg-456',
        emoji: ':thumbsup:',
      );

      expect(result.id, 'reaction-123');
      expect(result.messageId, 'msg-456');
      expect(result.userId, 'user-789');
      expect(result.emoji, ':thumbsup:');
    });

    test('removeReaction completes successfully', () async {
      when(mockClient.delete(
        argThat(anything),
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response('', 204));

      await expectLater(
        reactionService.removeReaction(
          reactionId: 'reaction-123',
        ),
        completes,
      );
    });

    test('getReactions returns list of Reactions', () async {
      final responseBody = '''
      {
        "reactions": [
          {
            "id": "reaction-1",
            "message_id": "msg-456",
            "user_id": "user-1",
            "username": "User1",
            "emoji": ":thumbsup:",
            "created_at": "2025-11-07T10:00:00Z"
          },
          {
            "id": "reaction-2",
            "message_id": "msg-456",
            "user_id": "user-2",
            "username": "User2",
            "emoji": ":heart:",
            "created_at": "2025-11-07T09:00:00Z"
          }
        ]
      }
      ''';

      when(mockClient.get(
        argThat(anything),
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await reactionService.getReactions('msg-456');

      expect(result.length, 2);
      expect(result[0].emoji, ':thumbsup:');
      expect(result[1].emoji, ':heart:');
    });

    test('getReactionSummary returns ReactionSummary', () async {
      final responseBody = '''
      {
        "message_id": "msg-456",
        "total_count": 15,
        "reactions": {
          ":thumbsup:": 10,
          ":heart:": 5
        },
        "user_reactions": [":thumbsup:"]
      }
      ''';

      when(mockClient.get(
        argThat(anything),
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await reactionService.getReactionSummary('msg-456');

      expect(result.messageId, 'msg-456');
      expect(result.totalCount, 15);
      expect(result.reactions[':thumbsup:'], 10);
      expect(result.reactions[':heart:'], 5);
      expect(result.userReactions, contains(':thumbsup:'));
    });

    test('getReactionUsers returns list of users', () async {
      final responseBody = '''
      {
        "users": [
          {
            "user_id": "user-1",
            "username": "User1"
          },
          {
            "user_id": "user-2",
            "username": "User2"
          }
        ]
      }
      ''';

      when(mockClient.get(
        argThat(anything),
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await reactionService.getReactionUsers(
        messageId: 'msg-456',
        emoji: ':thumbsup:',
      );

      expect(result.length, 2);
      expect(result[0]['user_id'], 'user-1');
      expect(result[1]['user_id'], 'user-2');
    });

    test('addReaction throws ApiException on error', () async {
      when(mockClient.post(
        argThat(anything),
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
        '{"error": "Message not found"}',
        404,
      ));

      expect(
        () => reactionService.addReaction(
          messageId: 'invalid-msg',
          emoji: ':thumbsup:',
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
