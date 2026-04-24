import 'package:logger/logger.dart';

/// Configuration options for AppMsgrClient
class AppMsgrConfig {
  /// GraphQL endpoint URL (if different from REST base URL)
  final String? graphqlUrl;

  /// Connection timeout duration
  final Duration timeout;

  /// Number of retry attempts for failed requests
  final int retryAttempts;

  /// Delay between retry attempts
  final Duration retryDelay;

  /// Enable offline queue for messages
  final bool enableOfflineQueue;

  /// Maximum number of messages in offline queue
  final int maxOfflineQueueSize;

  /// Enable debug logging
  final bool enableLogging;

  /// Logger instance
  final Logger? logger;

  /// Enable automatic reconnection for GraphQL subscriptions
  final bool enableAutoReconnect;

  /// Reconnection interval for GraphQL
  final Duration reconnectInterval;

  /// Enable exponential backoff for rate limiting
  final bool enableExponentialBackoff;

  /// Maximum backoff delay for rate limiting
  final Duration maxBackoffDelay;

  /// When true, [AppMsgrClient.dispose] wipes queued offline messages from
  /// disk. Set this to true on logout so a departing user's message content
  /// does not remain readable by the next user of the device.
  ///
  /// Defaults to false for backward compatibility.
  final bool clearOfflineQueueOnDispose;

  const AppMsgrConfig({
    this.graphqlUrl,
    this.timeout = const Duration(seconds: 30),
    this.retryAttempts = 3,
    this.retryDelay = const Duration(seconds: 1),
    this.enableOfflineQueue = true,
    this.maxOfflineQueueSize = 100,
    this.enableLogging = false,
    this.logger,
    this.enableAutoReconnect = true,
    this.reconnectInterval = const Duration(seconds: 5),
    this.enableExponentialBackoff = true,
    this.maxBackoffDelay = const Duration(seconds: 60),
    this.clearOfflineQueueOnDispose = false,
  });

  /// Create a copy with updated fields
  AppMsgrConfig copyWith({
    String? graphqlUrl,
    Duration? timeout,
    int? retryAttempts,
    Duration? retryDelay,
    bool? enableOfflineQueue,
    int? maxOfflineQueueSize,
    bool? enableLogging,
    Logger? logger,
    bool? enableAutoReconnect,
    Duration? reconnectInterval,
    bool? enableExponentialBackoff,
    Duration? maxBackoffDelay,
    bool? clearOfflineQueueOnDispose,
  }) {
    return AppMsgrConfig(
      graphqlUrl: graphqlUrl ?? this.graphqlUrl,
      timeout: timeout ?? this.timeout,
      retryAttempts: retryAttempts ?? this.retryAttempts,
      retryDelay: retryDelay ?? this.retryDelay,
      enableOfflineQueue: enableOfflineQueue ?? this.enableOfflineQueue,
      maxOfflineQueueSize: maxOfflineQueueSize ?? this.maxOfflineQueueSize,
      enableLogging: enableLogging ?? this.enableLogging,
      logger: logger ?? this.logger,
      enableAutoReconnect: enableAutoReconnect ?? this.enableAutoReconnect,
      reconnectInterval: reconnectInterval ?? this.reconnectInterval,
      enableExponentialBackoff: enableExponentialBackoff ?? this.enableExponentialBackoff,
      maxBackoffDelay: maxBackoffDelay ?? this.maxBackoffDelay,
      clearOfflineQueueOnDispose:
          clearOfflineQueueOnDispose ?? this.clearOfflineQueueOnDispose,
    );
  }
}
