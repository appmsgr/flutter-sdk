import 'package:flutter_test/flutter_test.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

/// Integration tests against real AppMsgr API
///
/// These tests require:
/// 1. Valid API key set in environment variable APPMSGR_API_KEY
/// 2. Network connection to api.appmsgr.com
///
/// Run with: flutter test test/integration/api_integration_test.dart
///
/// To skip these tests in CI, use: flutter test --exclude-tags=integration

void main() {
  // Get API key from environment
  const apiKey = String.fromEnvironment('APPMSGR_API_KEY');

  if (apiKey.isEmpty) {
    print('⚠️  Skipping integration tests - APPMSGR_API_KEY not set');
    print('   Set with: flutter test --dart-define=APPMSGR_API_KEY=your_key_here');
    return;
  }

  late AppMsgrClient client;
  String? testChannelId;
  String? testMessageId;

  setUpAll(() {
    client = AppMsgrClient(
      apiKey: apiKey,
      baseUrl: 'https://api.appmsgr.com',
      config: AppMsgrConfig(
        timeout: Duration(seconds: 30),
        retryAttempts: 2,
      ),
    );
  });

  tearDownAll(() async {
    // Cleanup: delete test channel if created
    if (testChannelId != null) {
      try {
        await client.channels.deleteChannel(testChannelId!);
      } catch (e) {
        print('Failed to cleanup test channel: $e');
      }
    }
    await client.dispose();
  });

  group('Integration Tests - Real API', () {
    test('should create a test channel', () async {
      final channel = await client.channels.createChannel(
        name: 'Flutter SDK Test Channel ${DateTime.now().millisecondsSinceEpoch}',
        description: 'Created by Flutter SDK integration tests',
        type: 'public',
      );

      expect(channel.id, isNotEmpty);
      expect(channel.name, contains('Flutter SDK Test Channel'));
      testChannelId = channel.id;

      print('✅ Created test channel: ${channel.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should send a message to the test channel', () async {
      expect(testChannelId, isNotNull, reason: 'Test channel must be created first');

      final message = await client.messages.sendMessage(
        channelId: testChannelId!,
        content: 'Hello from Flutter SDK integration test!',
        type: 'text',
      );

      expect(message.id, isNotEmpty);
      expect(message.content, 'Hello from Flutter SDK integration test!');
      expect(message.channelId, testChannelId);
      testMessageId = message.id;

      print('✅ Sent test message: ${message.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should retrieve the sent message', () async {
      expect(testMessageId, isNotNull, reason: 'Test message must be sent first');

      final message = await client.messages.getMessage(testMessageId!);

      expect(message.id, testMessageId);
      expect(message.content, 'Hello from Flutter SDK integration test!');

      print('✅ Retrieved message: ${message.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should list messages in the channel', () async {
      expect(testChannelId, isNotNull, reason: 'Test channel must be created first');

      final messagePage = await client.messages.getMessages(
        channelId: testChannelId!,
        limit: 10,
      );

      expect(messagePage.messages, isNotEmpty);
      expect(messagePage.messages.any((m) => m.id == testMessageId), isTrue);

      print('✅ Listed ${messagePage.messages.length} messages');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should update the test message', () async {
      expect(testMessageId, isNotNull, reason: 'Test message must be sent first');

      final updatedMessage = await client.messages.updateMessage(
        messageId: testMessageId!,
        content: 'Updated message from Flutter SDK test',
      );

      expect(updatedMessage.id, testMessageId);
      expect(updatedMessage.content, 'Updated message from Flutter SDK test');
      expect(updatedMessage.isEdited, isTrue);

      print('✅ Updated message: ${updatedMessage.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should add a reaction to the message', () async {
      expect(testMessageId, isNotNull, reason: 'Test message must be sent first');

      final reaction = await client.reactions.addReaction(
        messageId: testMessageId!,
        emoji: ':thumbsup:',
      );

      expect(reaction.id, isNotEmpty);
      expect(reaction.messageId, testMessageId);
      expect(reaction.emoji, ':thumbsup:');

      print('✅ Added reaction: ${reaction.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should get reactions for the message', () async {
      expect(testMessageId, isNotNull, reason: 'Test message must be sent first');

      final reactions = await client.reactions.getReactions(testMessageId!);

      expect(reactions, isNotEmpty);
      expect(reactions.any((r) => r.emoji == ':thumbsup:'), isTrue);

      print('✅ Retrieved ${reactions.length} reactions');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should get channel details', () async {
      expect(testChannelId, isNotNull, reason: 'Test channel must be created first');

      final channel = await client.channels.getChannel(testChannelId!);

      expect(channel.id, testChannelId);
      expect(channel.name, contains('Flutter SDK Test Channel'));

      print('✅ Retrieved channel: ${channel.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should list channels', () async {
      final channels = await client.channels.listChannels();

      expect(channels, isNotEmpty);
      expect(channels.any((c) => c.id == testChannelId), isTrue);

      print('✅ Listed ${channels.length} channels');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should archive the test channel', () async {
      expect(testChannelId, isNotNull, reason: 'Test channel must be created first');

      final archivedChannel = await client.channels.archiveChannel(testChannelId!);

      expect(archivedChannel.isArchived, isTrue);

      print('✅ Archived channel: ${archivedChannel.id}');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should handle API errors gracefully', () async {
      expect(
        () => client.messages.getMessage('invalid-message-id-12345'),
        throwsA(isA<ApiException>()),
      );

      print('✅ API error handling works correctly');
    }, timeout: Timeout(Duration(seconds: 30)));
  });

  group('Error Handling Tests', () {
    test('should throw ApiException for invalid API key', () async {
      final badClient = AppMsgrClient(
        apiKey: 'invalid-api-key-12345',
        baseUrl: 'https://api.appmsgr.com',
      );

      expect(
        () => badClient.channels.listChannels(),
        throwsA(isA<ApiException>()),
      );

      await badClient.dispose();
      print('✅ Invalid API key rejection works');
    }, timeout: Timeout(Duration(seconds: 30)));

    test('should handle network timeouts', () async {
      final timeoutClient = AppMsgrClient(
        apiKey: apiKey,
        baseUrl: 'https://api.appmsgr.com',
        config: AppMsgrConfig(
          timeout: Duration(milliseconds: 1), // Very short timeout
        ),
      );

      expect(
        () => timeoutClient.channels.listChannels(),
        throwsA(anything), // Will throw timeout or network error
      );

      await timeoutClient.dispose();
      print('✅ Timeout handling works');
    }, timeout: Timeout(Duration(seconds: 30)));
  });
}
