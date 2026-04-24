import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'models/message.dart';
import 'services/channel_service.dart';
import 'services/message_service.dart';
import 'services/reaction_service.dart';
import 'services/translation_service.dart';
import 'services/mail_service.dart';
import 'graphql/graphql_client.dart';
import 'offline/offline.dart';
import 'auth/auth_mode.dart';

/// Main AppMsgr client for REST API and GraphQL subscriptions.
///
/// This class is `final` so that subclasses cannot override header construction
/// or auth-mode enforcement.
final class AppMsgrClient {
  // Auth secrets are library-private so they don't leak through crash
  // reporters, DevTools object inspection, or accidental toString() of a
  // consuming widget.
  final String? _apiKey;
  final String? _userToken;

  final AuthMode authMode;
  final String baseUrl;
  final AppMsgrConfig config;
  final http.Client _httpClient;

  /// Channel management service
  late final ChannelService channels;

  /// Message operations service
  late final MessageService messages;

  /// Reaction operations service
  late final ReactionService reactions;

  /// Translation service
  late final TranslationService translations;

  /// Mail operations service
  late final MailService mail;

  /// GraphQL client for subscriptions
  late final AppMsgrGraphQLClient graphql;

  /// Offline queue manager
  OfflineQueueManager? _offlineQueue;

  bool _isInitialized = false;

  /// Create client with API key (tenant-level auth).
  ///
  /// PRODUCTION NOTE: never ship an API key in a mobile/web client. Use
  /// [AppMsgrClient.withUserToken] with a JWT minted by your own backend.
  AppMsgrClient.withApiKey({
    required String apiKey,
    this.baseUrl = 'https://api.appmsgr.com',
    AppMsgrConfig? config,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _userToken = null,
        authMode = AuthMode.apiKey,
        config = config ?? AppMsgrConfig(),
        _httpClient = httpClient ?? http.Client() {
    _initializeServices();
  }

  /// Create client with user token (user-level JWT auth).
  AppMsgrClient.withUserToken({
    required String userToken,
    this.baseUrl = 'https://api.appmsgr.com',
    AppMsgrConfig? config,
    http.Client? httpClient,
  })  : _apiKey = null,
        _userToken = userToken,
        authMode = AuthMode.userToken,
        config = config ?? AppMsgrConfig(),
        _httpClient = httpClient ?? http.Client() {
    _initializeServices();
  }

  /// Legacy constructor (defaults to API key mode).
  @Deprecated('Use AppMsgrClient.withApiKey() or AppMsgrClient.withUserToken()')
  AppMsgrClient({
    required String apiKey,
    this.baseUrl = 'https://api.appmsgr.com',
    AppMsgrConfig? config,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _userToken = null,
        authMode = AuthMode.apiKey,
        config = config ?? AppMsgrConfig(),
        _httpClient = httpClient ?? http.Client() {
    _initializeServices();
  }

  void _initializeServices() {
    _assertSecureBaseUrl(baseUrl);

    final authToken = authMode == AuthMode.apiKey ? _apiKey! : _userToken!;
    if (authToken.contains(RegExp(r'[\r\n]'))) {
      throw ArgumentError(
        'auth token must not contain CR/LF characters (header injection)',
      );
    }

    channels = ChannelService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: authMode,
      httpClient: _httpClient,
      config: this.config,
    );

    messages = MessageService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: authMode,
      httpClient: _httpClient,
      config: this.config,
    );

    reactions = ReactionService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: authMode,
      httpClient: _httpClient,
      config: this.config,
    );

    translations = TranslationService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: authMode,
      httpClient: _httpClient,
      config: this.config,
    );

    mail = MailService(
      baseUrl: baseUrl,
      authToken: authToken,
      authMode: authMode,
      httpClient: _httpClient,
      config: this.config,
    );

    graphql = AppMsgrGraphQLClient(
      graphqlUrl: this.config.graphqlUrl ?? '$baseUrl/graphql',
      authToken: authToken,
      authMode: authMode,
    );
  }

  /// Rejects `http://` base URLs in release builds. A plaintext base URL
  /// causes the Authorization header to travel over the network in clear text.
  static void _assertSecureBaseUrl(String baseUrl) {
    if (!kDebugMode && baseUrl.startsWith('http://')) {
      throw ArgumentError(
        'AppMsgr SDK requires HTTPS in release builds. Received: $baseUrl',
      );
    }
  }

  /// Initialize the client (call this before using offline queue features).
  Future<void> initialize() async {
    if (_isInitialized) return;

    if (config.enableOfflineQueue) {
      _offlineQueue = OfflineQueueManager(
        maxQueueSize: config.maxOfflineQueueSize,
        logger: config.logger,
        sendCallback: _sendQueuedMessage,
      );
      await _offlineQueue!.initialize();
    }

    _isInitialized = true;
  }

  /// Send a queued message
  Future<Message> _sendQueuedMessage(QueuedMessage queued) async {
    return await messages.sendMessage(
      channelId: queued.channelId,
      content: queued.content,
      parentMessageId: queued.parentId,
    );
  }

  /// Send a message (with offline queue support if enabled)
  Future<Message> sendMessage({
    required String channelId,
    required String content,
    String? type,
    Map<String, dynamic>? metadata,
    String? parentMessageId,
  }) async {
    // Try to send directly first
    try {
      return await messages.sendMessage(
        channelId: channelId,
        content: content,
        type: type,
        metadata: metadata,
        parentMessageId: parentMessageId,
      );
    } catch (e) {
      // If offline queue is enabled and message send fails, queue it
      if (config.enableOfflineQueue && _offlineQueue != null) {
        final queueId = await _offlineQueue!.enqueue(
          channelId: channelId,
          userId: 'queued',
          username: 'queued',
          content: content,
          parentId: parentMessageId,
        );
        config.logger?.i('Message queued with ID: $queueId');

        return Message(
          id: queueId,
          channelId: channelId,
          senderId: 'queued',
          senderUsername: 'queued',
          content: content,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          parentMessageId: parentMessageId,
        );
      }
      rethrow;
    }
  }

  /// Get offline queue status
  QueueStatus? getQueueStatus() {
    return _offlineQueue?.getStatus();
  }

  /// Process pending queued messages manually
  Future<void> processPendingMessages() async {
    await _offlineQueue?.processPendingMessages();
  }

  /// Get all queued messages
  List<QueuedMessage>? getQueuedMessages() {
    return _offlineQueue?.getAllMessages();
  }

  /// Clear all queued messages
  Future<void> clearQueue() async {
    await _offlineQueue?.clearAll();
  }

  /// Clear only failed messages from queue
  Future<void> clearFailedMessages() async {
    await _offlineQueue?.clearFailed();
  }

  /// Close all connections and cleanup resources.
  ///
  /// If [AppMsgrConfig.clearOfflineQueueOnDispose] is true, queued messages
  /// are wiped from disk before the box closes. Use this on logout.
  Future<void> dispose() async {
    if (config.clearOfflineQueueOnDispose) {
      await _offlineQueue?.clearAll();
    }
    _httpClient.close();
    graphql.dispose();
    await _offlineQueue?.dispose();
  }

  @override
  String toString() =>
      'AppMsgrClient(mode: $authMode, baseUrl: $baseUrl)';
}
