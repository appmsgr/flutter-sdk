import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

// AppMsgr client provider.
//
// In production, prefer JWT user tokens minted by your own backend
// (AppMsgrClient.withUserToken) over shipping an API key to clients.
final appMsgrClientProvider = Provider<AppMsgrClient>((ref) {
  const apiKey = String.fromEnvironment('APPMSGR_API_KEY');

  if (apiKey.isEmpty) {
    throw StateError(
      'APPMSGR_API_KEY is not set. Run with '
      '--dart-define=APPMSGR_API_KEY=appmsgr_live_xxx',
    );
  }

  return AppMsgrClient.withApiKey(
    apiKey: apiKey,
    baseUrl: 'https://api.appmsgr.com',
    config: const AppMsgrConfig(
      timeout: Duration(seconds: 30),
      retryAttempts: 3,
      enableOfflineQueue: true,
    ),
  );
});

// Channels list provider
final channelsProvider = FutureProvider<List<Channel>>((ref) async {
  final client = ref.watch(appMsgrClientProvider);

  try {
    return await client.channels.listChannels();
  } catch (e) {
    throw Exception('Failed to load channels: $e');
  }
});

// Messages provider for a specific channel
final messagesProvider = FutureProvider.family<MessagePage, String>(
  (ref, channelId) async {
    final client = ref.watch(appMsgrClientProvider);

    try {
      return await client.messages.getMessages(
        channelId: channelId,
        limit: 50,
      );
    } catch (e) {
      throw Exception('Failed to load messages: $e');
    }
  },
);

// Message stream provider for real-time updates
final messageStreamProvider = StreamProvider.family<Message, String>(
  (ref, channelId) {
    final client = ref.watch(appMsgrClientProvider);

    return client.graphql.subscribeToMessages(channelId).map(
      (data) => Message.fromJson(data),
    );
  },
);
