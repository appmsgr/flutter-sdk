import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import '../providers/appmsgr_provider.dart';
import '../widgets/message_list.dart';
import '../widgets/message_input.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String channelId;

  const ChatScreen({
    super.key,
    required this.channelId,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final List<Message> _messages = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadInitialMessages();
    _subscribeToMessages();
  }

  Future<void> _loadInitialMessages() async {
    try {
      final messagesPage = await ref.read(
        messagesProvider(widget.channelId).future,
      );

      setState(() {
        _messages.addAll(messagesPage.messages.reversed);
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  void _subscribeToMessages() {
    // Listen to real-time message stream
    ref.listen(
      messageStreamProvider(widget.channelId),
      (previous, next) {
        next.when(
          data: (message) {
            setState(() {
              // Add new message if not already in list
              if (!_messages.any((m) => m.id == message.id)) {
                _messages.add(message);
              }
            });
          },
          loading: () {},
          error: (error, stack) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Subscription error: $error')),
            );
          },
        );
      },
    );
  }

  Future<void> _sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    try {
      final client = ref.read(appMsgrClientProvider);
      final message = await client.messages.sendMessage(
        channelId: widget.channelId,
        content: content.trim(),
      );

      // Message will arrive via subscription, but add optimistically
      setState(() {
        if (!_messages.any((m) => m.id == message.id)) {
          _messages.add(message);
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    }
  }

  Future<void> _addReaction(String messageId, String emoji) async {
    try {
      final client = ref.read(appMsgrClientProvider);
      await client.reactions.addReaction(
        messageId: messageId,
        emoji: emoji,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add reaction: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInitialMessages,
            tooltip: 'Refresh messages',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.red.shade900,
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Error: $_error',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  TextButton(
                    onPressed: _loadInitialMessages,
                    child: const Text(
                      'Retry',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Text('No messages yet. Be the first to chat!'),
                  )
                : MessageList(
                    messages: _messages,
                    onReaction: _addReaction,
                  ),
          ),
          MessageInput(onSend: _sendMessage),
        ],
      ),
    );
  }
}
