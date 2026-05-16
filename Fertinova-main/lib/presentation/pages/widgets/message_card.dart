import 'package:flutter/material.dart';
import '../../../../domain/entities/stream_message_entity.dart';
import '../../../../domain/entities/alert_level.dart';

class MessageCard extends StatefulWidget {
  final StreamMessageEntity message;
  final Map<int, List<StreamMessageEntity>> replies;
  final bool isEngineer;
  final void Function(String content)? onReply;
  final VoidCallback onExpand;

  const MessageCard({
    super.key,
    required this.message,
    required this.replies,
    required this.isEngineer,
    this.onReply,
    required this.onExpand,
  });

  @override
  State<MessageCard> createState() => _MessageCardState();
}

class _MessageCardState extends State<MessageCard> {
  bool _expanded = false;
  final _replyCtrl = TextEditingController();

  Color get _alertColor => switch (widget.message.alertLevel) {
    AlertLevel.safe => Colors.green.shade600,
    AlertLevel.moderate => Colors.orange.shade700,
    AlertLevel.dangerous => Colors.red.shade700,
    null => Colors.transparent,
  };

  String get _alertLabel => switch (widget.message.alertLevel) {
    AlertLevel.safe => 'SAFE',
    AlertLevel.moderate => 'MODERATE',
    AlertLevel.dangerous => 'DANGEROUS',
    null => '',
  };

  IconData get _alertIcon => switch (widget.message.alertLevel) {
    AlertLevel.safe => Icons.check_circle,
    AlertLevel.moderate => Icons.warning_amber_rounded,
    AlertLevel.dangerous => Icons.dangerous,
    null => Icons.message,
  };

  String get _metricStatus {
    if (widget.message.alertLevel == null) {
      return 'N/A';
    }
    return widget.message.alertLevel!.isSafe ? 'Normal' : 'Alert';
  }

  Color get _metricStatusColor {
    if (widget.message.alertLevel == null) {
      return Colors.white70;
    }
    return widget.message.alertLevel!.isSafe ? Colors.white70 : Colors.white;
  }

  FontWeight get _metricStatusWeight {
    if (widget.message.alertLevel == null) {
      return FontWeight.normal;
    }
    return widget.message.alertLevel!.isSafe ? FontWeight.normal : FontWeight.bold;
  }

  @override
  Widget build(BuildContext context) {
    final isAlert = widget.message.isAlert;
    final msgReplies = widget.replies[widget.message.id] ?? [];

    return Card(
      elevation: isAlert ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isAlert
            ? BorderSide(color: _alertColor, width: 2)
            : BorderSide.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Alert header ──
          if (isAlert)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _alertColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
              ),
              child: Row(
                children: [
                  Icon(_alertIcon, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    _alertLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  // stream info
                  Text(
                    'Metric: $_metricStatus',
                    style: TextStyle(
                      color: _metricStatusColor,
                      fontSize: 11,
                      fontWeight: _metricStatusWeight,
                    ),
                  ),
                ],
              ),
            ),

          // ── Body ──
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.message.content ?? '',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isAlert ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),

                // stream analysis values
                if (widget.message.value != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Value: ${widget.message.value}  •  Status: ${widget.message.status ?? 'N/A'}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],

                const SizedBox(height: 6),
                Text(
                  _formatTime(widget.message.createdAt),
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),

                // ── Replies (only for regular messages) ──
                if (!isAlert) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() => _expanded = !_expanded);
                      if (_expanded) widget.onExpand();
                    },
                    child: Text(
                      _expanded
                          ? 'Hide replies'
                          : 'View replies (${msgReplies.length})',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_expanded) ...[
                    const SizedBox(height: 8),
                    ...msgReplies.map(
                      (r) => Container(
                        margin: const EdgeInsets.only(left: 16, bottom: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.content ?? '',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatTime(r.createdAt),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Reply input — للـ users فقط مش الـ engineer
                    if (widget.onReply != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _replyCtrl,
                              decoration: InputDecoration(
                                hintText: 'Write a reply...',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: () {
                              final t = _replyCtrl.text.trim();
                              if (t.isEmpty) return;
                              widget.onReply!(t);
                              _replyCtrl.clear();
                            },
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }
}
