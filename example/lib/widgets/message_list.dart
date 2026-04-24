import 'package:flutter/material.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

class MessageList extends StatelessWidget {
  final List<Message> messages;
  final Function(String messageId, String emoji) onReaction;

  const MessageList({
    super.key,
    required this.messages,
    required this.onReaction,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      reverse: false,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isFirstInGroup = index == 0 ||
            messages[index - 1].senderId != message.senderId;

        return Padding(
          padding: EdgeInsets.only(
            top: isFirstInGroup ? 16 : 4,
            bottom: 4,
          ),
          child: MessageBubble(
            message: message,
            showSenderName: isFirstInGroup,
            onReaction: (emoji) {
              final messageId = message.id;
              if (messageId != null) {
                onReaction(messageId, emoji);
              }
            },
          ),
        );
      },
    );
  }
}

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool showSenderName;
  final Function(String emoji) onReaction;

  const MessageBubble({
    super.key,
    required this.message,
    required this.showSenderName,
    required this.onReaction,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showReactionPicker(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showSenderName)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 4),
              child: Text(
                message.senderUsername ?? 'Unknown',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (message.reactionSummary != null &&
                    message.reactionSummary!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: message.reactionSummary!.entries.map((entry) {
                      return InkWell(
                        onTap: () => onReaction(entry.key),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(entry.key),
                              const SizedBox(width: 4),
                              Text(
                                '${entry.value}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  _formatTimestamp(message.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showReactionPicker(BuildContext context) {
    final commonEmojis = ['👍', '❤️', '😂', '🎉', '🔥', '👎', '😮', '😢'];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'React to message',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: commonEmojis.map((emoji) {
                return InkWell(
                  onTap: () {
                    onReaction(emoji);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }
}
