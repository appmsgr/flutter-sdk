import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import '../models/message.dart';
import 'queued_message.dart';

/// Manages offline message queue with automatic sync
class OfflineQueueManager {
  // Namespaced to avoid collisions with other packages using Hive.
  static const String _boxName = 'appmsgr_offline_messages';
  final int maxQueueSize;
  final Logger? logger;
  final Future<Message> Function(QueuedMessage) sendCallback;

  Box<Map>? _box;
  Timer? _syncTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isProcessing = false;

  OfflineQueueManager({
    required this.maxQueueSize,
    required this.sendCallback,
    this.logger,
  });

  /// Initialize the offline queue
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();
      _box = await Hive.openBox<Map>(_boxName);

      // Listen for connectivity changes
      _connectivitySubscription = Connectivity()
          .onConnectivityChanged
          .listen(_onConnectivityChanged);

      // Start periodic sync timer
      _syncTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => processPendingMessages(),
      );

      logger?.i('Offline queue initialized with ${_box?.length ?? 0} messages');
    } catch (e) {
      logger?.e('Failed to initialize offline queue', error: e);
      rethrow;
    }
  }

  /// Add a message to the queue
  Future<String> enqueue({
    required String channelId,
    required String userId,
    required String username,
    required String content,
    String? parentId,
  }) async {
    if (_box == null) {
      throw StateError('Offline queue not initialized');
    }

    // Check queue size limit
    if (_box!.length >= maxQueueSize) {
      logger?.w('Offline queue full, rejecting message');
      throw StateError('Offline queue is full');
    }

    final message = QueuedMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      channelId: channelId,
      userId: userId,
      username: username,
      content: content,
      parentId: parentId,
      status: QueuedMessageStatus.pending,
      queuedAt: DateTime.now(),
    );

    await _box!.put(message.id, message.toJson());
    logger?.i('Message queued: ${message.id}');

    // Try to send immediately if online
    processPendingMessages();

    return message.id;
  }

  /// Process all pending messages in the queue
  Future<void> processPendingMessages() async {
    if (_box == null || _isProcessing) return;

    _isProcessing = true;

    try {
      final pendingMessages = _box!.values
          .map((json) => QueuedMessage.fromJson(Map<String, dynamic>.from(json)))
          .where((msg) => msg.status == QueuedMessageStatus.pending ||
                         msg.status == QueuedMessageStatus.failed)
          .toList()
        ..sort((a, b) => a.queuedAt.compareTo(b.queuedAt));

      if (pendingMessages.isEmpty) {
        return;
      }

      logger?.i('Processing ${pendingMessages.length} pending messages');

      for (final queuedMessage in pendingMessages) {
        await _sendMessage(queuedMessage);
      }
    } catch (e) {
      logger?.e('Error processing pending messages', error: e);
    } finally {
      _isProcessing = false;
    }
  }

  /// Send a single queued message
  Future<void> _sendMessage(QueuedMessage queuedMessage) async {
    if (_box == null) return;

    try {
      // Mark as sending
      await _updateMessage(queuedMessage.copyWith(
        status: QueuedMessageStatus.sending,
        attempts: queuedMessage.attempts + 1,
      ));

      // Attempt to send
      await sendCallback(queuedMessage);

      // Mark as sent and remove from queue
      await _box!.delete(queuedMessage.id);
      logger?.i('Message sent and removed from queue: ${queuedMessage.id}');
    } catch (e) {
      logger?.e('Failed to send queued message: ${queuedMessage.id}', error: e);

      // Mark as failed
      await _updateMessage(queuedMessage.copyWith(
        status: QueuedMessageStatus.failed,
        error: e.toString(),
      ));
    }
  }

  /// Update a message in the queue
  Future<void> _updateMessage(QueuedMessage message) async {
    if (_box == null) return;
    await _box!.put(message.id, message.toJson());
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final isConnected = results.isNotEmpty &&
                        results.any((result) => result != ConnectivityResult.none);

    if (isConnected) {
      logger?.i('Connectivity restored, processing pending messages');
      processPendingMessages();
    }
  }

  /// Get current queue status
  QueueStatus getStatus() {
    if (_box == null) {
      return QueueStatus(
        pendingCount: 0,
        failedCount: 0,
        totalCount: 0,
      );
    }

    final messages = _box!.values
        .map((json) => QueuedMessage.fromJson(Map<String, dynamic>.from(json)))
        .toList();

    return QueueStatus(
      pendingCount: messages
          .where((m) => m.status == QueuedMessageStatus.pending)
          .length,
      failedCount: messages
          .where((m) => m.status == QueuedMessageStatus.failed)
          .length,
      totalCount: messages.length,
    );
  }

  /// Get all queued messages
  List<QueuedMessage> getAllMessages() {
    if (_box == null) return [];

    return _box!.values
        .map((json) => QueuedMessage.fromJson(Map<String, dynamic>.from(json)))
        .toList()
      ..sort((a, b) => a.queuedAt.compareTo(b.queuedAt));
  }

  /// Clear all messages from the queue
  Future<void> clearAll() async {
    if (_box == null) return;
    await _box!.clear();
    logger?.i('Offline queue cleared');
  }

  /// Clear only failed messages
  Future<void> clearFailed() async {
    if (_box == null) return;

    final failedIds = _box!.values
        .map((json) => QueuedMessage.fromJson(Map<String, dynamic>.from(json)))
        .where((m) => m.status == QueuedMessageStatus.failed)
        .map((m) => m.id)
        .toList();

    for (final id in failedIds) {
      await _box!.delete(id);
    }

    logger?.i('Cleared ${failedIds.length} failed messages');
  }

  /// Dispose of the queue manager
  Future<void> dispose() async {
    _syncTimer?.cancel();
    await _connectivitySubscription?.cancel();
    await _box?.close();
    logger?.i('Offline queue disposed');
  }
}

/// Status of the offline queue
class QueueStatus {
  final int pendingCount;
  final int failedCount;
  final int totalCount;

  const QueueStatus({
    required this.pendingCount,
    required this.failedCount,
    required this.totalCount,
  });

  @override
  String toString() {
    return 'QueueStatus(pending: $pendingCount, failed: $failedCount, total: $totalCount)';
  }
}
