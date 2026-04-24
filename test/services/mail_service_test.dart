import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:http/http.dart' as http;
import 'package:appmsgr_flutter/src/config.dart';
import 'package:appmsgr_flutter/src/services/mail_service.dart';
import 'package:appmsgr_flutter/src/auth/auth_mode.dart';

@GenerateMocks([http.Client])
import 'mail_service_test.mocks.dart';

void main() {
  late MailService mailService;
  late MockClient mockClient;

  setUp(() {
    mockClient = MockClient();
    mailService = MailService(
      baseUrl: 'https://api.appmsgr.com',
      authToken: 'test_auth_token',
      authMode: AuthMode.apiKey,
      httpClient: mockClient,
      config: AppMsgrConfig(),
    );
  });

  group('MailService', () {
    test('sendMail returns Mail object', () async {
      // Arrange
      const mailJson = {
        'mail_id': 'mail_123',
        'tenant_id': 'tenant_123',
        'sender_id': 'sender_123',
        'sender_type': 'player',
        'subject': 'Test Mail',
        'body': 'Test body',
        'original_language': 'en',
        'mail_type': 'player',
        'priority': 'normal',
        'recipient_type': 'player',
        'sent_at': '2025-11-10T00:00:00.000Z',
        'created_at': '2025-11-10T00:00:00.000Z',
        'updated_at': '2025-11-10T00:00:00.000Z',
        'is_read': false,
        'is_archived': false,
        'is_deleted': false,
      };

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
            '${mailJson.toString().replaceAll('{', '{"').replaceAll(': ', '": "').replaceAll(', ', '", "').replaceAll('}', '"}')}',
            201,
          ));

      // Act
      final mail = await mailService.sendMail(
        tenantId: 'tenant_123',
        senderId: 'sender_123',
        subject: 'Test Mail',
        body: 'Test body',
        recipientType: 'player',
        recipientIds: ['recipient_123'],
      );

      // Assert
      expect(mail.mailId, 'mail_123');
      expect(mail.subject, 'Test Mail');
    });

    test('getInbox returns MailPage', () async {
      // Arrange
      final mockResponse = {
        'mail': [
          {
            'mail_id': 'mail_123',
            'tenant_id': 'tenant_123',
            'sender_id': 'sender_123',
            'sender_type': 'system',
            'subject': 'Welcome',
            'body': 'Welcome to the game!',
            'original_language': 'en',
            'mail_type': 'welcome',
            'priority': 'high',
            'recipient_type': 'player',
            'sent_at': '2025-11-10T00:00:00.000Z',
            'created_at': '2025-11-10T00:00:00.000Z',
            'updated_at': '2025-11-10T00:00:00.000Z',
            'is_read': false,
            'is_archived': false,
            'is_deleted': false,
          }
        ],
        'total': 1,
        'has_more': false,
      };

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(
            '${mockResponse.toString()}',
            200,
          ));

      // Act
      final mailPage = await mailService.getInbox(
        tenantId: 'tenant_123',
        playerId: 'player_123',
      );

      // Assert
      expect(mailPage.total, 1);
      expect(mailPage.mail.length, 1);
      expect(mailPage.mail.first.subject, 'Welcome');
    });

    test('getMailById returns single Mail object', () async {
      // Arrange
      final mockResponse = {
        'mail_id': 'mail_123',
        'tenant_id': 'tenant_123',
        'sender_id': 'sender_123',
        'sender_type': 'player',
        'subject': 'Test Mail',
        'body': 'Test body',
        'original_language': 'en',
        'mail_type': 'player',
        'priority': 'normal',
        'recipient_type': 'player',
        'sent_at': '2025-11-10T00:00:00.000Z',
        'created_at': '2025-11-10T00:00:00.000Z',
        'updated_at': '2025-11-10T00:00:00.000Z',
        'is_read': false,
        'is_archived': false,
        'is_deleted': false,
      };

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(
            '${mockResponse.toString()}',
            200,
          ));

      // Act
      final mail = await mailService.getMailById(
        mailId: 'mail_123',
        playerId: 'player_123',
      );

      // Assert
      expect(mail.mailId, 'mail_123');
      expect(mail.subject, 'Test Mail');
    });

    test('claimAttachments returns ClaimAttachmentsResponse', () async {
      // Arrange
      final mockResponse = {
        'mail_id': 'mail_123',
        'tenant_id': 'tenant_123',
        'attachments': [
          {
            'type': 'resource',
            'id': 'gold',
            'name': 'Gold',
            'amount': 1000,
          }
        ],
        'recipient_id': 'recipient_123',
        'player_id': 'player_123',
        'attachments_claimed': true,
        'claimed_at': '2025-11-10T00:00:00.000Z',
      };

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
            '${mockResponse.toString()}',
            200,
          ));

      // Act
      final response = await mailService.claimAttachments(
        mailId: 'mail_123',
        playerId: 'player_123',
      );

      // Assert
      expect(response.mailId, 'mail_123');
      expect(response.attachmentsClaimed, true);
      expect(response.attachments.length, 1);
      expect(response.attachments.first.name, 'Gold');
      expect(response.attachments.first.amount, 1000);
    });

    test('getUnreadCount returns UnreadCount', () async {
      // Arrange
      final mockResponse = {
        'unread_count': 5,
      };

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(
            '${mockResponse.toString()}',
            200,
          ));

      // Act
      final unreadCount = await mailService.getUnreadCount(
        tenantId: 'tenant_123',
        playerId: 'player_123',
      );

      // Assert
      expect(unreadCount.unreadCount, 5);
    });
  });
}
