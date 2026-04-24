import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

import 'message_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late MockClient mockClient;
  late TranslationService translationService;
  const authToken = 'test-auth-token';
  const baseUrl = 'https://api.test.com';

  setUp(() {
    mockClient = MockClient();
    translationService = TranslationService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: AuthMode.apiKey,
      httpClient: mockClient,
      config: AppMsgrConfig(),
    );
  });

  group('TranslationService', () {
    test('translateMessage returns translation', () async {
      final responseBody = '''
      {
        "message_id": "msg-123",
        "original_text": "Hello",
        "translated_text": "Hola",
        "source_language": "en",
        "target_language": "es",
        "confidence": 0.99
      }
      ''';

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await translationService.translateMessage(
        messageId: 'msg-123',
        targetLanguage: 'es',
      );

      expect(result['message_id'], 'msg-123');
      expect(result['original_text'], 'Hello');
      expect(result['translated_text'], 'Hola');
      expect(result['source_language'], 'en');
      expect(result['target_language'], 'es');

      verify(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).called(1);
    });

    test('translateMessage with source language', () async {
      final responseBody = '''
      {
        "message_id": "msg-123",
        "original_text": "Bonjour",
        "translated_text": "Hello",
        "source_language": "fr",
        "target_language": "en",
        "confidence": 0.98
      }
      ''';

      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await translationService.translateMessage(
        messageId: 'msg-123',
        targetLanguage: 'en',
        sourceLanguage: 'fr',
      );

      expect(result['original_text'], 'Bonjour');
      expect(result['translated_text'], 'Hello');
      expect(result['source_language'], 'fr');
    });

    test('detectLanguage returns language info', () async {
      final responseBody = '''
      {
        "message_id": "msg-123",
        "detected_language": "es",
        "confidence": 0.95,
        "alternatives": [
          {"language": "pt", "confidence": 0.03},
          {"language": "ca", "confidence": 0.02}
        ]
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await translationService.detectLanguage(
        messageId: 'msg-123',
      );

      expect(result['detected_language'], 'es');
      expect(result['confidence'], 0.95);
      expect(result['alternatives'], isA<List>());
    });

    test('getSupportedLanguages returns list of languages', () async {
      final responseBody = '''
      {
        "languages": [
          {"code": "en", "name": "English"},
          {"code": "es", "name": "Spanish"},
          {"code": "fr", "name": "French"},
          {"code": "de", "name": "German"}
        ]
      }
      ''';

      when(mockClient.get(
        any,
        headers: anyNamed('headers'),
      )).thenAnswer((_) async => http.Response(responseBody, 200));

      final result = await translationService.getSupportedLanguages();

      expect(result.length, 4);
      expect(result[0]['code'], 'en');
      expect(result[1]['code'], 'es');
      expect(result[2]['code'], 'fr');
      expect(result[3]['code'], 'de');
    });

    test('translateMessage throws ApiException on error', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
        '{"error": "Message not found"}',
        404,
      ));

      expect(
        () => translationService.translateMessage(
          messageId: 'invalid-msg',
          targetLanguage: 'es',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('translateMessage throws ApiException on unsupported language', () async {
      when(mockClient.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
      )).thenAnswer((_) async => http.Response(
        '{"error": "Unsupported language code"}',
        400,
      ));

      expect(
        () => translationService.translateMessage(
          messageId: 'msg-123',
          targetLanguage: 'invalid',
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
