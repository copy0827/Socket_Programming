import 'package:flutter/material.dart';
import '../models/chat_room.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import '../services/api_client.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';

class ChatScreen extends StatefulWidget {
  final ChatRoom chatRoom;

  const ChatScreen({super.key, required this.chatRoom});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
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

  // 예시 메시지 데이터
  List<ChatMessage> _getExampleMessages() {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: '1',
        senderId: widget.chatRoom.memberIds.firstWhere(
          (id) => id != _currentUserId,
          orElse: () => 'user2',
        ),
        senderName: widget.chatRoom.name,
        content: '안녕하세요!',
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: '2',
        senderId: _currentUserId ?? 'user1',
        senderName: '나',
        content: '네, 안녕하세요!',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 50)),
      ),
      ChatMessage(
        id: '3',
        senderId: widget.chatRoom.memberIds.firstWhere(
          (id) => id != _currentUserId,
          orElse: () => 'user2',
        ),
        senderName: widget.chatRoom.name,
        content: '오늘 날씨가 정말 좋네요',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 30)),
      ),
      ChatMessage(
        id: '4',
        senderId: _currentUserId ?? 'user1',
        senderName: '나',
        content: '맞아요! 산책하기 좋은 날씨예요',
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
      ChatMessage(
        id: '5',
        senderId: widget.chatRoom.memberIds.firstWhere(
          (id) => id != _currentUserId,
          orElse: () => 'user2',
        ),
        senderName: widget.chatRoom.name,
        content: '주말에 같이 가볼까요?',
        timestamp: now.subtract(const Duration(minutes: 30)),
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

  @override
  Widget build(BuildContext context) {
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
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey[300],
              child: Text(
                widget.chatRoom.name[0],
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              widget.chatRoom.name,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.black87),
            onPressed: () {
              // 전화 기능
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: Colors.black87),
            onPressed: () {
              // 영상 통화 기능
            },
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
            onWhisper: null, // 1대1 채팅에서는 귓말 기능 없음
          ),
        ],
      ),
    );
  }
}

