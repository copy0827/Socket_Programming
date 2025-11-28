import 'package:flutter/material.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;
  final Function(String)? onWhisper;
  final List<String>? memberIds; // 그룹 채팅 멤버 목록 (귓말용)

  const ChatInput({
    super.key,
    required this.onSend,
    this.onWhisper,
    this.memberIds,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  bool _isWhisperMode = false;
  String? _whisperTargetId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (_isWhisperMode && _whisperTargetId != null && widget.onWhisper != null) {
      widget.onWhisper!('$_whisperTargetId:$text');
      _isWhisperMode = false;
      _whisperTargetId = null;
    } else {
      widget.onSend(text);
    }

    _controller.clear();
  }

  void _showWhisperDialog() {
    if (widget.memberIds == null || widget.memberIds!.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('귓말 대상 선택'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: widget.memberIds!.map((memberId) {
            return ListTile(
              title: Text('사용자 $memberId'),
              onTap: () {
                setState(() {
                  _isWhisperMode = true;
                  _whisperTargetId = memberId;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (widget.memberIds != null && widget.memberIds!.isNotEmpty)
              IconButton(
                icon: Icon(
                  Icons.lock_outline,
                  color: _isWhisperMode ? Colors.purple : Colors.grey,
                ),
                onPressed: _showWhisperDialog,
                tooltip: '귓말',
              ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: _isWhisperMode ? '귓말 메시지 입력...' : '메시지 입력...',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSend(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFEE500),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.black87),
                onPressed: _handleSend,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

