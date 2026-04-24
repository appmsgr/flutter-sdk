import 'package:flutter_test/flutter_test.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

void main() {
  group('AppMsgrClient', () {
    test('can be instantiated with required parameters', () {
      final client = AppMsgrClient.withApiKey(
        apiKey: 'test-api-key',
        baseUrl: 'https://test.api.com',
      );

      expect(client, isNotNull);
      expect(client.authMode, AuthMode.apiKey);
      expect(client.baseUrl, 'https://test.api.com');
    });

    test('uses default baseUrl when not provided', () {
      final client = AppMsgrClient.withApiKey(
        apiKey: 'test-api-key',
      );

      expect(client.baseUrl, 'https://api.appmsgr.com');
    });

    test('withUserToken sets user-token auth mode', () {
      final client = AppMsgrClient.withUserToken(
        userToken: 'test-jwt-token',
      );

      expect(client.authMode, AuthMode.userToken);
    });

    test('toString does not leak credentials', () {
      final client = AppMsgrClient.withApiKey(apiKey: 'super-secret-key');
      expect(client.toString(), isNot(contains('super-secret-key')));
    });

    test('rejects auth token containing CR/LF', () {
      expect(
        () => AppMsgrClient.withApiKey(apiKey: 'bad\r\nInjected: evil'),
        throwsArgumentError,
      );
    });

    test('initializes all services', () {
      final client = AppMsgrClient.withApiKey(
        apiKey: 'test-api-key',
      );

      expect(client.channels, isA<ChannelService>());
      expect(client.messages, isA<MessageService>());
      expect(client.reactions, isA<ReactionService>());
      expect(client.translations, isA<TranslationService>());
      expect(client.graphql, isA<AppMsgrGraphQLClient>());
    });

    test('uses custom config when provided', () {
      final config = AppMsgrConfig(
        timeout: Duration(seconds: 60),
        retryAttempts: 5,
        enableOfflineQueue: false,
      );

      final client = AppMsgrClient.withApiKey(
        apiKey: 'test-api-key',
        config: config,
      );

      expect(client.config.timeout, Duration(seconds: 60));
      expect(client.config.retryAttempts, 5);
      expect(client.config.enableOfflineQueue, false);
    });

    test('dispose closes connections', () {
      final client = AppMsgrClient.withApiKey(
        apiKey: 'test-api-key',
      );

      expect(() => client.dispose(), returnsNormally);
    });
  });

  group('AppMsgrConfig', () {
    test('has correct default values', () {
      final config = AppMsgrConfig();

      expect(config.timeout, Duration(seconds: 30));
      expect(config.retryAttempts, 3);
      expect(config.retryDelay, Duration(seconds: 1));
      expect(config.enableOfflineQueue, true);
      expect(config.maxOfflineQueueSize, 100);
      expect(config.enableLogging, false);
      expect(config.enableAutoReconnect, true);
      expect(config.reconnectInterval, Duration(seconds: 5));
    });

    test('copyWith creates new instance with updated values', () {
      final config = AppMsgrConfig();
      final updated = config.copyWith(
        timeout: Duration(seconds: 45),
        retryAttempts: 5,
      );

      expect(updated.timeout, Duration(seconds: 45));
      expect(updated.retryAttempts, 5);
      expect(updated.retryDelay, Duration(seconds: 1)); // Unchanged
    });

    test('copyWith preserves original when no changes', () {
      final config = AppMsgrConfig(timeout: Duration(seconds: 20));
      final updated = config.copyWith();

      expect(updated.timeout, Duration(seconds: 20));
    });
  });
}
