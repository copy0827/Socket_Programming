import 'package:flutter/material.dart';
import '../models/chat_room.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import '../services/api_client.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';

class GroupChatScreen extends StatefulWidget {
  final ChatRoom chatRoom;

  const GroupChatScreen({super.key, required this.chatRoom});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final _apiClient = ApiClient();
  late final ChatService _chatService;
  late final AuthService _authService;
  String? _currentUserId;
  List<ChatMessage> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chatService = ChatService(_apiClient.dio);
    _authService = _apiClient.authService;
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    // 현재 사용자 ID 가져오기
    _currentUserId = await _authService.getCurrentUserId();
    
    // 메시지 로드
    await _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    try {
      final messages = await _chatService.getMessages(widget.chatRoom.id);
      if (mounted) {
        setState(() {
          _messages = messages;
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      // API 호출 실패 시 예시 메시지 사용
      if (mounted) {
        setState(() {
          _messages = _getExampleMessages();
          _isLoading = false;
        });
        _scrollToBottom();
      }
    }
  }

  // 예시 그룹 채팅 메시지 데이터
  List<ChatMessage> _getExampleMessages() {
    final now = DateTime.now();
    final otherMembers = widget.chatRoom.memberIds
        .where((id) => id != _currentUserId)
        .toList();
    
    return [
      ChatMessage(
        id: '1',
        senderId: otherMembers.isNotEmpty ? otherMembers[0] : 'user2',
        senderName: '김철수',
        content: '안녕하세요 모두!',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      ChatMessage(
        id: '2',
        senderId: otherMembers.length > 1 ? otherMembers[1] : 'user3',
        senderName: '이영희',
        content: '네 안녕하세요!',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 50)),
      ),
      ChatMessage(
        id: '3',
        senderId: _currentUserId ?? 'user1',
        senderName: '나',
        content: '회의 일정 확인해주세요',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 30)),
      ),
      ChatMessage(
        id: '4',
        senderId: otherMembers.length > 2 ? otherMembers[2] : 'user4',
        senderName: '박민수',
        content: '네 확인했습니다',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 30)),
      ),
      ChatMessage(
        id: '5',
        senderId: _currentUserId ?? 'user1',
        senderName: '나',
        content: '고맙습니다!',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 20)),
        type: MessageType.whisper,
        whisperTargetId: otherMembers.isNotEmpty ? otherMembers[0] : 'user2',
      ),
      ChatMessage(
        id: '6',
        senderId: otherMembers.isNotEmpty ? otherMembers[0] : 'user2',
        senderName: '김철수',
        content: '내일 오전 10시에 만나요',
        timestamp: now.subtract(const Duration(minutes: 30)),
      ),
      ChatMessage(
        id: '7',
        senderId: _currentUserId ?? 'user1',
        senderName: '나',
        content: '알겠습니다!',
        timestamp: now.subtract(const Duration(minutes: 15)),
      ),
    ];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleSend(String text) async {
    if (_currentUserId == null) return;

    try {
      final newMessage = await _chatService.sendMessage(
        roomId: widget.chatRoom.id,
        content: text,
      );

      setState(() {
        _messages.add(newMessage);
      });

      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('메시지 전송에 실패했습니다: $e')),
        );
      }
    }
  }

  Future<void> _handleWhisper(String whisperData) async {
    if (_currentUserId == null) return;

    // whisperData 형식: "targetUserId:message"
    final parts = whisperData.split(':');
    if (parts.length < 2) return;

    final targetUserId = parts[0];
    final message = parts.sublist(1).join(':');

    try {
      final newMessage = await _chatService.sendWhisper(
        roomId: widget.chatRoom.id,
        targetUserId: targetUserId,
        content: message,
      );

      setState(() {
        _messages.add(newMessage);
      });

      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('귓말 전송에 실패했습니다: $e')),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showGroupInfo() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey[300],
              child: const Icon(Icons.group, size: 40, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            Text(
              widget.chatRoom.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '멤버',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...widget.chatRoom.memberIds.map((memberId) => ListTile(
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[300],
                    child: Text(
                      memberId[0].toUpperCase(),
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                  title: Text('사용자 $memberId'),
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 현재 사용자를 제외한 멤버 목록 (귓말 대상)
    final whisperTargets = _currentUserId != null
        ? widget.chatRoom.memberIds
            .where((id) => id != _currentUserId)
            .toList()
        : <String>[];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFEE500),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey[300],
                  child: const Icon(Icons.group, color: Colors.black87),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFEE500),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.group,
                      size: 12,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.chatRoom.name,
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.black87),
            onPressed: _showGroupInfo,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onPressed: () {
              // 더보기 메뉴
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      // 귓말 메시지는 보낸 사람이거나 받는 사람인 경우에만 표시
                      final shouldShow = _currentUserId != null &&
                          (message.senderId == _currentUserId ||
                              message.type != MessageType.whisper ||
                              message.whisperTargetId == _currentUserId);
                      
                      if (!shouldShow) {
                        return const SizedBox.shrink();
                      }

                      return MessageBubble(
                        message: message,
                        isMe: message.senderId == _currentUserId,
                        currentUserId: _currentUserId ?? '',
                      );
                    },
                  ),
          ),
          ChatInput(
            onSend: _handleSend,
            onWhisper: _handleWhisper,
            memberIds: whisperTargets,
          ),
        ],
      ),
    );
  }
}

