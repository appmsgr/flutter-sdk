import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

import 'message_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late MockClient mockClient;
  late ChannelService channelService;
  const authToken = 'test-auth-token';
  const baseUrl = 'https://api.test.com';

  setUp(() {
    mockClient = MockClient();
    channelService = ChannelService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: AuthMode.apiKey,
      httpClient: mockClient,
      config: AppMsgrConfig(),
    );
  });

  group('ChannelService', () {
    test('createChannel returns Channel on success', () async {
      final responseBody = '''
      {
        "id": "ch-123",
        "name": "Test Channel",
        "description": "A test channel",
        "type": "public",
        "owner_id": "user-123",
        "is_archived": false,
        "member_count": 1,
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T10:00:00Z"
      }
      ''';

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await channelService.createChannel(
        name: 'Test Channel',
        description: 'A test channel',
        type: 'public',
      );

      expect(result.id, 'ch-123');
      expect(result.name, 'Test Channel');
      expect(result.description, 'A test channel');
      expect(result.type, 'public');
      expect(result.isArchived, false);

      verify(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).called(1);
    });

    test('getChannel returns Channel on success', () async {
      final responseBody = '''
      {
        "id": "ch-123",
        "name": "Test Channel",
        "type": "public",
        "owner_id": "user-123",
        "is_archived": false,
        "member_count": 5,
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T10:00:00Z"
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await channelService.getChannel('ch-123');

      expect(result.id, 'ch-123');
      expect(result.name, 'Test Channel');
      expect(result.memberCount, 5);
    });

    test('listChannels returns list of Channels', () async {
      final responseBody = '''
      {
        "channels": [
          {
            "id": "ch-1",
            "name": "Channel 1",
            "type": "public",
            "owner_id": "user-1",
            "is_archived": false,
            "member_count": 10,
            "created_at": "2025-11-07T10:00:00Z",
            "updated_at": "2025-11-07T10:00:00Z"
          },
          {
            "id": "ch-2",
            "name": "Channel 2",
            "type": "private",
            "owner_id": "user-2",
            "is_archived": false,
            "member_count": 5,
            "created_at": "2025-11-07T09:00:00Z",
            "updated_at": "2025-11-07T09:00:00Z"
          }
        ]
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await channelService.listChannels();

      expect(result.length, 2);
      expect(result[0].id, 'ch-1');
      expect(result[0].name, 'Channel 1');
      expect(result[1].id, 'ch-2');
      expect(result[1].name, 'Channel 2');
    });

    test('updateChannel returns updated Channel', () async {
      final responseBody = '''
      {
        "id": "ch-123",
        "name": "Updated Channel",
        "description": "Updated description",
        "type": "public",
        "owner_id": "user-123",
        "is_archived": false,
        "member_count": 5,
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T11:00:00Z"
      }
      ''';

      when(mockClient.put(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await channelService.updateChannel(
        channelId: 'ch-123',
        name: 'Updated Channel',
        description: 'Updated description',
      );

      expect(result.name, 'Updated Channel');
      expect(result.description, 'Updated description');
    });

    test('archiveChannel returns archived Channel', () async {
      final responseBody = '''
      {
        "id": "ch-123",
        "name": "Test Channel",
        "type": "public",
        "owner_id": "user-123",
        "is_archived": true,
        "member_count": 5,
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T11:00:00Z"
      }
      ''';

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await channelService.archiveChannel('ch-123');

      expect(result.isArchived, true);
    });

    test('unarchiveChannel returns unarchived Channel', () async {
      final responseBody = '''
      {
        "id": "ch-123",
        "name": "Test Channel",
        "type": "public",
        "owner_id": "user-123",
        "is_archived": false,
        "member_count": 5,
        "created_at": "2025-11-07T10:00:00Z",
        "updated_at": "2025-11-07T11:00:00Z"
      }
      ''';

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await channelService.unarchiveChannel('ch-123');

      expect(result.isArchived, false);
    });

    test('deleteChannel completes successfully', () async {
      when(mockClient.delete(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response('', 204));

      await expectLater(
        channelService.deleteChannel('ch-123'),
        completes,
      );

      verify(mockClient.delete(
        any,
        headers: anyNamed('headers'),
      )).called(1);
    });

    test('addMember completes successfully', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response('{"success": true}', 200));

      await expectLater(
        channelService.addMember(
          channelId: 'ch-123',
          userId: 'user-456',
        ),
        completes,
      );
    });

    test('removeMember completes successfully', () async {
      when(mockClient.delete(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response('', 204));

      await expectLater(
        channelService.removeMember(
          channelId: 'ch-123',
          userId: 'user-456',
        ),
        completes,
      );
    });

    test('createChannel throws ApiException on error', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
        '{"error": "Channel name already exists"}',
        409,
      ));

      expect(
        () => channelService.createChannel(name: 'Duplicate'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
