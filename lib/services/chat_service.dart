import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/chat_room.dart';
import '../models/chat_message.dart';

class ChatService {
  final Dio _dio;

  ChatService(this._dio);

  // 채팅방 목록 가져오기
  Future<List<ChatRoom>> getChatRooms() async {
    try {
      final response = await _dio.get(ApiConfig.chatRooms);
      
      if (response.data == null) {
        throw Exception('서버 응답이 없습니다');
      }
      
      List<dynamic> data;
      if (response.data is List) {
        // 응답이 직접 List인 경우
        data = response.data as List<dynamic>;
      } else if (response.data is Map) {
        // 응답이 Map이고 data 필드가 있는 경우
        final responseData = response.data as Map<String, dynamic>;
        if (responseData.containsKey('data')) {
          if (responseData['data'] is List) {
            data = responseData['data'] as List<dynamic>;
          } else {
            throw Exception('응답 데이터 형식이 올바르지 않습니다');
          }
        } else {
          throw Exception('응답에 data 필드가 없습니다');
        }
      } else {
        throw Exception('응답 형식이 올바르지 않습니다: ${response.data.runtimeType}');
      }
      
      return data.map((json) => ChatRoom.fromJson(json)).toList();
    } on DioException catch (e) {
      print('채팅방 목록 로드 실패: ${e.message}');
      print('응답 데이터: ${e.response?.data}');
      rethrow; // 예외를 다시 던져서 상위에서 처리하도록
    } catch (e) {
      print('채팅방 목록 파싱 오류: $e');
      rethrow;
    }
  }

  // 특정 채팅방의 메시지 가져오기
  Future<List<ChatMessage>> getMessages(String roomId, {int? page, int? size}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (size != null) queryParams['size'] = size;

      final response = await _dio.get(
        '${ApiConfig.chatMessages}/$roomId',
        queryParameters: queryParams,
      );
      
      if (response.data == null) {
        throw Exception('서버 응답이 없습니다');
      }
      
      List<dynamic> data;
      if (response.data is List) {
        data = response.data as List<dynamic>;
      } else if (response.data is Map) {
        final responseData = response.data as Map<String, dynamic>;
        if (responseData.containsKey('data') && responseData['data'] is List) {
          data = responseData['data'] as List<dynamic>;
        } else {
          throw Exception('응답 데이터 형식이 올바르지 않습니다');
        }
      } else {
        throw Exception('응답 형식이 올바르지 않습니다: ${response.data.runtimeType}');
      }
      
      return data.map((json) => ChatMessage.fromJson(json)).toList();
    } on DioException catch (e) {
      print('메시지 로드 실패: ${e.message}');
      print('응답 데이터: ${e.response?.data}');
      rethrow;
    } catch (e) {
      print('메시지 파싱 오류: $e');
      rethrow;
    }
  }

  // 메시지 전송
  Future<ChatMessage> sendMessage({
    required String roomId,
    required String content,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.sendMessage,
        data: {
          'roomId': roomId,
          'content': content,
        },
      );
      
      final data = response.data['data'] ?? response.data;
      return ChatMessage.fromJson(data);
    } on DioException catch (e) {
      throw Exception('메시지 전송에 실패했습니다: ${_handleError(e)}');
    }
  }

  // 귓말 전송
  Future<ChatMessage> sendWhisper({
    required String roomId,
    required String targetUserId,
    required String content,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.sendWhisper,
        data: {
          'roomId': roomId,
          'targetUserId': targetUserId,
          'content': content,
        },
      );
      
      final data = response.data['data'] ?? response.data;
      return ChatMessage.fromJson(data);
    } on DioException catch (e) {
      throw Exception('귓말 전송에 실패했습니다: ${_handleError(e)}');
    }
  }

  // 새 채팅방 생성 (1대1)
  Future<ChatRoom> createDirectChat(String targetUserId) async {
    try {
      final response = await _dio.post(
        ApiConfig.chatRooms,
        data: {
          'type': 'DIRECT',
          'memberIds': [targetUserId],
        },
      );
      
      final data = response.data['data'] ?? response.data;
      return ChatRoom.fromJson(data);
    } on DioException catch (e) {
      throw Exception('채팅방 생성에 실패했습니다: ${_handleError(e)}');
    }
  }

  // 새 그룹 채팅방 생성
  Future<ChatRoom> createGroupChat({
    required String name,
    required List<String> memberIds,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.chatRooms,
        data: {
          'type': 'GROUP',
          'name': name,
          'memberIds': memberIds,
        },
      );
      
      final data = response.data['data'] ?? response.data;
      return ChatRoom.fromJson(data);
    } on DioException catch (e) {
      throw Exception('그룹 채팅방 생성에 실패했습니다: ${_handleError(e)}');
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'] as String;
      }
      return '서버 오류가 발생했습니다';
    }
    return '네트워크 오류가 발생했습니다';
  }
}





