import 'package:flutter/material.dart';
import '../models/chat_room.dart';
import 'chat_screen.dart';
import 'group_chat_screen.dart';
import '../services/api_client.dart';
import '../services/chat_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _apiClient = ApiClient();
  late final ChatService _chatService;
  List<ChatRoom> _chatRooms = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chatService = ChatService(_apiClient.dio);
    _loadChatRooms();
  }

  Future<void> _loadChatRooms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final rooms = await _chatService.getChatRooms();
      if (mounted) {
        setState(() {
          _chatRooms = rooms;
          _isLoading = false;
        });
      }
    } catch (e) {
      // API 호출 실패 시 예시 데이터 사용
      print('채팅방 목록 로드 실패, 예시 데이터 사용: $e');
      if (mounted) {
        setState(() {
          _chatRooms = _getExampleChatRooms();
          _isLoading = false;
          // 에러 메시지는 표시하지 않고 조용히 예시 데이터 사용
        });
      }
    }
  }

  // 예시 채팅방 데이터
  List<ChatRoom> _getExampleChatRooms() {
    final now = DateTime.now();
    return [
      ChatRoom(
        id: '1',
        name: '김철수',
        type: ChatRoomType.direct,
        memberIds: ['user1', 'user2'],
        lastMessage: '안녕하세요! 오늘 회의 시간 확인했어요?',
        lastMessageTime: now.subtract(const Duration(minutes: 5)),
      ),
      ChatRoom(
        id: '2',
        name: '이영희',
        type: ChatRoomType.direct,
        memberIds: ['user1', 'user3'],
        lastMessage: '네, 알겠습니다. 내일 오전에 보내드릴게요!',
        lastMessageTime: now.subtract(const Duration(hours: 2)),
      ),
      ChatRoom(
        id: '3',
        name: '프로젝트 팀',
        type: ChatRoomType.group,
        memberIds: ['user1', 'user2', 'user3', 'user4', 'user5'],
        lastMessage: '박민수: 회의 일정 확인해주세요',
        lastMessageTime: now.subtract(const Duration(hours: 3)),
      ),
      ChatRoom(
        id: '4',
        name: '친구들',
        type: ChatRoomType.group,
        memberIds: ['user1', 'user2', 'user3'],
        lastMessage: '주말에 만나요!',
        lastMessageTime: now.subtract(const Duration(days: 1)),
      ),
      ChatRoom(
        id: '5',
        name: '박민수',
        type: ChatRoomType.direct,
        memberIds: ['user1', 'user4'],
        lastMessage: '감사합니다!',
        lastMessageTime: now.subtract(const Duration(days: 2)),
      ),
      ChatRoom(
        id: '6',
        name: '동아리 모임',
        type: ChatRoomType.group,
        memberIds: ['user1', 'user2', 'user3', 'user4', 'user5', 'user6'],
        lastMessage: '이번 주 토요일 오후 2시에 만나요',
        lastMessageTime: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays == 0) {
      final hour = time.hour;
      final minute = time.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (difference.inDays == 1) {
      return '어제';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}일 전';
    } else {
      return '${time.month}/${time.day}';
    }
  }

  void _navigateToChat(ChatRoom room) {
    if (room.type == ChatRoomType.direct) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(chatRoom: room),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GroupChatScreen(chatRoom: room),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFEE500),
        elevation: 0,
        title: const Text(
          '채팅',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {
              // 검색 기능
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
      body: RefreshIndicator(
        onRefresh: _loadChatRooms,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadChatRooms,
                          child: const Text('다시 시도'),
                        ),
                      ],
                    ),
                  )
                : _chatRooms.isEmpty
                    ? const Center(
                        child: Text('채팅방이 없습니다'),
                      )
                    : ListView.builder(
                        itemCount: _chatRooms.length,
                        itemBuilder: (context, index) {
          final room = _chatRooms[index];
          return InkWell(
            onTap: () => _navigateToChat(room),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.grey[300],
                        child: room.type == ChatRoomType.group
                            ? const Icon(Icons.group, color: Colors.black87)
                            : Text(
                                room.name[0],
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.black87,
                                ),
                              ),
                      ),
                      if (room.type == ChatRoomType.group)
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                room.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              _formatTime(room.lastMessageTime),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          room.lastMessage ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 새 채팅 시작
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('새 채팅'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('1대1 채팅'),
                    onTap: () {
                      Navigator.pop(context);
                      // 1대1 채팅 시작 로직
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.group),
                    title: const Text('그룹 채팅'),
                    onTap: () {
                      Navigator.pop(context);
                      // 그룹 채팅 시작 로직
                    },
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: const Color(0xFFFEE500),
        child: const Icon(Icons.edit, color: Colors.black87),
      ),
    );
  }
}

