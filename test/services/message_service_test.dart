import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

import 'message_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late MockClient mockClient;
  late MessageService messageService;
  const authToken = 'test-auth-token';
  const baseUrl = 'https://api.test.com';

  setUp(() {
    mockClient = MockClient();
    messageService = MessageService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: AuthMode.apiKey,
      httpClient: mockClient,
      config: AppMsgrConfig(),
    );
  });

  group('MessageService', () {
    test('sendMessage returns Message on success', () async {
      final responseBody = '''
      {
        "message": {
          "id": "msg-123",
          "channel_id": "channel-456",
          "sender_id": "user-789",
          "sender_username": "TestUser",
          "content": "Hello World",
          "created_at": "2025-11-07T10:00:00Z",
          "updated_at": "2025-11-07T10:00:00Z"
        }
      }
      ''';

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await messageService.sendMessage(
        channelId: 'channel-456',
        content: 'Hello World',
      );

      expect(result.id, 'msg-123');
      expect(result.channelId, 'channel-456');
      expect(result.content, 'Hello World');

      verify(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).called(1);
    });

    test('getMessage returns Message on success', () async {
      final responseBody = '''
      {
        "id": "msg-123",
        "channel_id": "channel-456",
        "sender_id": "user-789",
        "sender_username": "TestUser",
        "content": "Hello World",
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T10:00:00Z"
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await messageService.getMessage('msg-123');

      expect(result.id, 'msg-123');
      expect(result.content, 'Hello World');
    });

    test('getMessages returns MessagePage with messages', () async {
      final responseBody = '''
      {
        "messages": [
          {
            "id": "msg-1",
            "channel_id": "channel-456",
            "sender_id": "user-1",
            "sender_username": "User1",
            "content": "Message 1",
            "created_at": "2025-11-07T10:00:00Z",
            "updated_at": "2025-11-07T10:00:00Z"
          },
          {
            "id": "msg-2",
            "channel_id": "channel-456",
            "sender_id": "user-2",
            "sender_username": "User2",
            "content": "Message 2",
            "created_at": "2025-11-07T09:00:00Z",
            "updated_at": "2025-11-07T09:00:00Z"
          }
        ],
        "pageInfo": {
          "has_next_page": true,
          "next_cursor": "cursor-123",
          "total_count": 100
        }
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await messageService.getMessages(
        channelId: 'channel-456',
        limit: 2,
      );

      expect(result.messages.length, 2);
      expect(result.messages[0].id, 'msg-1');
      expect(result.messages[1].id, 'msg-2');
      expect(result.pageInfo.hasNextPage, true);
    });

    test('updateMessage returns updated Message', () async {
      final responseBody = '''
      {
        "id": "msg-123",
        "channel_id": "channel-456",
        "sender_id": "user-789",
        "sender_username": "TestUser",
        "content": "Updated content",
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T11:00:00Z"
      }
      ''';

      when(mockClient.put(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await messageService.updateMessage(
        messageId: 'msg-123',
        content: 'Updated content',
      );

      expect(result.content, 'Updated content');
      expect(result.updatedAt?.isAfter(result.createdAt), true);
    });

    test('deleteMessage completes successfully', () async {
      when(mockClient.delete(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response('', 204));

      await expectLater(
        messageService.deleteMessage('msg-123'),
        completes,
      );

      verify(mockClient.delete(
        any,
        headers: anyNamed('headers'),
      )).called(1);
    });

    test('sendMessage throws AppMsgrApiException on 404', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
        '{"error": "Channel not found"}',
        404,
      ));

      expect(
        () => messageService.sendMessage(
          channelId: 'invalid-channel',
          content: 'Test',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('sendMessage throws AppMsgrApiException on 401', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
        '{"error": "Unauthorized"}',
        401,
      ));

      expect(
        () => messageService.sendMessage(
          channelId: 'channel-456',
          content: 'Test',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('searchMessages returns messages matching query', () async {
      final responseBody = '''
      {
        "messages": [
          {
            "id": "msg-1",
            "channel_id": "channel-456",
            "sender_id": "user-1",
            "sender_username": "User1",
            "content": "Hello world",
            "created_at": "2025-11-07T10:00:00Z",
            "updated_at": "2025-11-07T10:00:00Z"
          }
        ],
        "pageInfo": {
          "has_next_page": false,
          "next_cursor": null,
          "total_count": 1
        }
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await messageService.searchMessages(
        channelId: 'channel-456',
        query: 'hello',
      );

      expect(result.messages.length, 1);
      expect(result.messages[0].content, 'Hello world');
    });

    test('markAsRead completes successfully', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response('{"success": true}', 200));

      await expectLater(
        messageService.markAsRead(channelId: 'ch-123', messageId: 'msg-123'),
        completes,
      );
    });
  });
}
