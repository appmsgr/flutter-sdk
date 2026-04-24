import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../auth/auth_mode.dart';

/// GraphQL client for real-time subscriptions
class AppMsgrGraphQLClient {
  final String graphqlUrl;
  final String authToken;
  final AuthMode authMode;
  late final GraphQLClient _client;
  final Map<String, StreamSubscription> _subscriptions = {};

  AppMsgrGraphQLClient({
    required this.graphqlUrl,
    required this.authToken,
    required this.authMode,
  }) {
    // Block plaintext HTTP in release builds — MitM intercepts auth tokens.
    if (!kDebugMode && graphqlUrl.startsWith('http://')) {
      throw ArgumentError(
        'AppMsgr SDK requires HTTPS in release builds. '
        'Received: $graphqlUrl',
      );
    }
    // Defense-in-depth: auth tokens are interpolated into headers, so reject
    // any CR/LF that could split headers.
    if (authToken.contains(RegExp(r'[\r\n]'))) {
      throw ArgumentError('authToken must not contain CR/LF characters');
    }

    final httpLink = HttpLink(graphqlUrl);

    final authLink = AuthLink(
      getToken: () => 'Bearer $authToken',
    );

    // Derive the WebSocket URL from the HTTP URL. Use Uri manipulation — a
    // naive string replace corrupts URLs where the hostname also appears in
    // the path (e.g. https://host/api/host/graphql).
    final wsUrl = _toWebSocketUrl(graphqlUrl);

    final wsLink = WebSocketLink(
      wsUrl,
      // AppMsgr server uses graphql-ws library which requires graphql-transport-ws protocol
      subProtocol: GraphQLProtocol.graphqlTransportWs,
      config: SocketClientConfig(
        autoReconnect: true,
        inactivityTimeout: const Duration(seconds: 30),
        initialPayload: () => {
          'Authorization': 'Bearer $authToken',
        },
      ),
    );

    final link = Link.split(
      (request) => request.isSubscription,
      wsLink,
      authLink.concat(httpLink),
    );

    _client = GraphQLClient(
      link: link,
      cache: GraphQLCache(),
    );
  }

  /// Converts an `http(s)://` URL to `ws(s)://` with an explicit default port.
  ///
  /// The explicit port works around a `graphql_flutter` bug where
  /// `WebSocketLink` ignores the scheme's default port (wss → 443, ws → 80)
  /// and attempts to connect on port 0.
  static String _toWebSocketUrl(String httpUrl) {
    final uri = Uri.parse(httpUrl);
    final isSecure = uri.scheme == 'https';
    final wsScheme = isSecure ? 'wss' : 'ws';
    final explicitPort = uri.hasPort ? uri.port : (isSecure ? 443 : 80);
    return uri.replace(scheme: wsScheme, port: explicitPort).toString();
  }

  /// Subscribe to new messages in a channel
  Stream<Map<String, dynamic>> subscribeToMessages(String channelId) {
    const subscription = '''
      subscription OnNewMessage(\$channelId: ID!) {
        messageCreated(channelId: \$channelId) {
          id
          channelId
          senderId
          senderUsername
          content
          type
          metadata
          parentMessageId
          createdAt
          updatedAt
          isDeleted
          isEdited
          originalLanguage
        }
      }
    ''';

    final operation = SubscriptionOptions(
      document: gql(subscription),
      variables: {'channelId': channelId},
    );

    return _client.subscribe(operation)
        .where((result) => !result.hasException && result.data?['messageCreated'] != null)
        .map((result) => result.data!['messageCreated'] as Map<String, dynamic>);
  }

  /// Subscribe to message updates in a channel
  Stream<Map<String, dynamic>> subscribeToMessageUpdates(String channelId) {
    const subscription = '''
      subscription OnMessageUpdated(\$channelId: ID!) {
        messageUpdated(channelId: \$channelId) {
          id
          channelId
          content
          metadata
          updatedAt
          isEdited
        }
      }
    ''';

    final operation = SubscriptionOptions(
      document: gql(subscription),
      variables: {'channelId': channelId},
    );

    return _client.subscribe(operation)
        .where((result) => !result.hasException && result.data?['messageUpdated'] != null)
        .map((result) => result.data!['messageUpdated'] as Map<String, dynamic>);
  }

  /// Subscribe to message deletions in a channel
  Stream<Map<String, dynamic>> subscribeToMessageDeletions(String channelId) {
    const subscription = '''
      subscription OnMessageDeleted(\$channelId: ID!) {
        messageDeleted(channelId: \$channelId) {
          id
          channelId
          isDeleted
        }
      }
    ''';

    final operation = SubscriptionOptions(
      document: gql(subscription),
      variables: {'channelId': channelId},
    );

    return _client.subscribe(operation)
        .where((result) => !result.hasException && result.data?['messageDeleted'] != null)
        .map((result) => result.data!['messageDeleted'] as Map<String, dynamic>);
  }

  /// Subscribe to reactions in a channel
  Stream<Map<String, dynamic>> subscribeToReactions(String channelId) {
    const subscription = '''
      subscription OnReactionAdded(\$channelId: ID!) {
        reactionAdded(channelId: \$channelId) {
          id
          messageId
          userId
          username
          emoji
          createdAt
        }
      }
    ''';

    final operation = SubscriptionOptions(
      document: gql(subscription),
      variables: {'channelId': channelId},
    );

    return _client.subscribe(operation)
        .where((result) => !result.hasException && result.data?['reactionAdded'] != null)
        .map((result) => result.data!['reactionAdded'] as Map<String, dynamic>);
  }

  /// Subscribe to reaction removals in a channel
  Stream<Map<String, dynamic>> subscribeToReactionRemovals(String channelId) {
    const subscription = '''
      subscription OnReactionRemoved(\$channelId: ID!) {
        reactionRemoved(channelId: \$channelId) {
          id
          messageId
          userId
          emoji
        }
      }
    ''';

    final operation = SubscriptionOptions(
      document: gql(subscription),
      variables: {'channelId': channelId},
    );

    return _client.subscribe(operation)
        .where((result) => !result.hasException && result.data?['reactionRemoved'] != null)
        .map((result) => result.data!['reactionRemoved'] as Map<String, dynamic>);
  }

  /// Subscribe to typing indicators
  Stream<Map<String, dynamic>> subscribeToTyping(String channelId) {
    const subscription = '''
      subscription OnUserTyping(\$channelId: ID!) {
        userTyping(channelId: \$channelId) {
          userId
          username
          channelId
          isTyping
        }
      }
    ''';

    final operation = SubscriptionOptions(
      document: gql(subscription),
      variables: {'channelId': channelId},
    );

    return _client.subscribe(operation)
        .where((result) => !result.hasException && result.data?['userTyping'] != null)
        .map((result) => result.data!['userTyping'] as Map<String, dynamic>);
  }

  /// Close all subscriptions and connections
  void dispose() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    _subscriptions.clear();
  }
}
