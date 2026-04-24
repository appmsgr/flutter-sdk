import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import '../providers/appmsgr_provider.dart';

/// Mail screen showing inbox with mail claiming functionality
class MailScreen extends ConsumerStatefulWidget {
  const MailScreen({super.key});

  @override
  ConsumerState<MailScreen> createState() => _MailScreenState();
}

class _MailScreenState extends ConsumerState<MailScreen> {
  final String _playerId = 'example_player_123';
  List<Mail> _mailList = [];
  bool _isLoading = false;
  String? _error;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadInbox();
    _loadUnreadCount();
  }

  Future<void> _loadInbox() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final client = ref.read(appMsgrClientProvider);
      final inbox = await client.mail.getInbox(
        tenantId: 'example_tenant_id',
        playerId: _playerId,
        limit: 50,
        unreadOnly: false,
        includeArchived: false,
      );

      setState(() {
        _mailList = inbox.mail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final client = ref.read(appMsgrClientProvider);
      final count = await client.mail.getUnreadCount(
        tenantId: 'example_tenant_id',
        playerId: _playerId,
      );

      setState(() {
        _unreadCount = count.unreadCount;
      });
    } catch (e) {
      debugPrint('Error loading unread count: $e');
    }
  }

  Future<void> _markAsRead(Mail mail) async {
    try {
      final client = ref.read(appMsgrClientProvider);
      await client.mail.markAsRead(
        mailId: mail.mailId,
        playerId: _playerId,
      );

      setState(() {
        final index = _mailList.indexWhere((m) => m.mailId == mail.mailId);
        if (index != -1) {
          _mailList[index] = Mail(
            mailId: mail.mailId,
            tenantId: mail.tenantId,
            serverId: mail.serverId,
            senderId: mail.senderId,
            senderType: mail.senderType,
            senderUsername: mail.senderUsername,
            senderDisplayName: mail.senderDisplayName,
            subject: mail.subject,
            body: mail.body,
            originalLanguage: mail.originalLanguage,
            translations: mail.translations,
            mailType: mail.mailType,
            category: mail.category,
            priority: mail.priority,
            recipientType: mail.recipientType,
            icon: mail.icon,
            highlightColor: mail.highlightColor,
            expiresAt: mail.expiresAt,
            metadata: mail.metadata,
            sentAt: mail.sentAt,
            createdAt: mail.createdAt,
            updatedAt: mail.updatedAt,
            isRead: true,
            readAt: DateTime.now(),
            isArchived: mail.isArchived,
            archivedAt: mail.archivedAt,
            isDeleted: mail.isDeleted,
            deletedAt: mail.deletedAt,
          );
        }
      });

      _loadUnreadCount();
    } catch (e) {
      _showError('Failed to mark as read: $e');
    }
  }

  Future<void> _claimAttachments(Mail mail) async {
    try {
      final client = ref.read(appMsgrClientProvider);
      final result = await client.mail.claimAttachments(
        mailId: mail.mailId,
        playerId: _playerId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Claimed ${result.attachments.length} attachment(s)!',
            ),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () => _showAttachmentDetails(result.attachments),
            ),
          ),
        );

        // Refresh inbox
        _loadInbox();
      }
    } catch (e) {
      _showError('Failed to claim attachments: $e');
    }
  }

  void _showAttachmentDetails(List<MailAttachment> attachments) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Claimed Attachments'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: attachments.map((attachment) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    if (attachment.icon != null)
                      Image.network(
                        attachment.icon!,
                        width: 32,
                        height: 32,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.inventory),
                      )
                    else
                      const Icon(Icons.inventory),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attachment.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${attachment.type}${attachment.amount != null ? ' x${attachment.amount}' : ''}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _hasUnclaimedAttachments(Mail mail) {
    return mail.metadata != null &&
        mail.metadata!['attachments'] != null &&
        (mail.metadata!['attachments'] as List).isNotEmpty &&
        !(mail.metadata!['attachments_claimed'] ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mail Inbox'),
        actions: [
          if (_unreadCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Badge(
                  label: Text('$_unreadCount'),
                  child: const Icon(Icons.mail),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInbox,
            tooltip: 'Refresh inbox',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadInbox,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _mailList.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.mail_outline, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No mail yet'),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadInbox,
                      child: ListView.builder(
                        itemCount: _mailList.length,
                        itemBuilder: (context, index) {
                          final mail = _mailList[index];
                          final hasAttachments = _hasUnclaimedAttachments(mail);

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            elevation: mail.isRead ? 1 : 3,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: mail.highlightColor != null
                                    ? _parseColor(mail.highlightColor!)
                                    : null,
                                child: mail.icon != null
                                    ? Image.network(
                                        mail.icon!,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.mail),
                                      )
                                    : Icon(
                                        hasAttachments
                                            ? Icons.attach_file
                                            : Icons.mail,
                                      ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      mail.subject,
                                      style: TextStyle(
                                        fontWeight: mail.isRead
                                            ? FontWeight.normal
                                            : FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (hasAttachments)
                                    const Icon(
                                      Icons.redeem,
                                      size: 18,
                                      color: Colors.amber,
                                    ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mail.senderDisplayName ??
                                        mail.senderUsername ??
                                        'System',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    mail.body,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (hasAttachments) ...[
                                    const SizedBox(height: 8),
                                    ElevatedButton.icon(
                                      onPressed: () => _claimAttachments(mail),
                                      icon: const Icon(Icons.redeem, size: 16),
                                      label: const Text('Claim Attachments'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.amber,
                                        foregroundColor: Colors.black,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              trailing: Text(
                                _formatDate(mail.sentAt),
                                style: const TextStyle(fontSize: 12),
                              ),
                              onTap: () {
                                if (!mail.isRead) {
                                  _markAsRead(mail);
                                }
                                _showMailDetails(mail);
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  void _showMailDetails(Mail mail) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(mail.subject),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'From: ${mail.senderDisplayName ?? mail.senderUsername ?? 'System'}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(mail.body),
              if (_hasUnclaimedAttachments(mail)) ...[
                const SizedBox(height: 16),
                const Divider(),
                const Text(
                  'Attachments:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...(mail.metadata!['attachments'] as List).map((attachment) {
                  final a = MailAttachment.fromJson(attachment);
                  return ListTile(
                    leading: a.icon != null
                        ? Image.network(
                            a.icon!,
                            width: 32,
                            height: 32,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.inventory),
                          )
                        : const Icon(Icons.inventory),
                    title: Text(a.name),
                    trailing: a.amount != null ? Text('x${a.amount}') : null,
                  );
                }),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _claimAttachments(mail);
                  },
                  icon: const Icon(Icons.redeem),
                  label: const Text('Claim All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 7) {
      return '${date.month}/${date.day}';
    } else if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
