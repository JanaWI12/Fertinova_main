import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/alert_level.dart';
import '../../bloc/stream_analysis/stream_analysis_bloc.dart';
import '../../bloc/stream_analysis/stream_analysis_event.dart';

class SendMessageBottomSheet extends StatefulWidget {
  final bool isAlert;

  const SendMessageBottomSheet({super.key, required this.isAlert});

  @override
  State<SendMessageBottomSheet> createState() => _SendMessageBottomSheetState();
}

class _SendMessageBottomSheetState extends State<SendMessageBottomSheet> {
  final TextEditingController _contentController = TextEditingController();
  AlertLevel _selectedLevel = AlertLevel.safe;

  Color get _levelColor => switch (_selectedLevel) {
    AlertLevel.safe => Colors.green.shade600,
    AlertLevel.moderate => Colors.orange.shade700,
    AlertLevel.dangerous => Colors.red.shade700,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            widget.isAlert ? '🚨 Send Alert Message' : '💬 Send Message',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Alert level selector
          if (widget.isAlert) ...[
            const Text('Alert Level', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: AlertLevel.values.map((level) {
                final isSelected = _selectedLevel == level;
                final color = switch (level) {
                  AlertLevel.safe => Colors.green.shade600,
                  AlertLevel.moderate => Colors.orange.shade700,
                  AlertLevel.dangerous => Colors.red.shade700,
                };
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedLevel = level),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? color : color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: color, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          level.name.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : color,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // Message content
          TextField(
            controller: _contentController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: widget.isAlert
                  ? 'Describe the alert situation...'
                  : 'Type your message...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 16),

          // Send button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                widget.isAlert ? _levelColor : Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(widget.isAlert ? Icons.notifications_active : Icons.send),
              label: Text(widget.isAlert ? 'Send Alert to All Users' : 'Send Message'),
              onPressed: _handleSend,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _handleSend() {
    final content = _contentController.text.trim();
    if (content.isEmpty) return;

    final bloc = context.read<StreamAnalysisBloc>();

    if (widget.isAlert) {
      bloc.add(SendAlertMessageEvent(
        metric: '',
        alertLevel: _selectedLevel,
        content: content,
      ));
    } else {
      bloc.add(SendRegularMessageEvent(
        metric: '',
        content: content,
      ));
    }

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }
}