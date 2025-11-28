import 'package:json_annotation/json_annotation.dart';

part 'chat_room.g.dart';

enum ChatRoomType {
  @JsonValue('DIRECT')
  direct, // 1대1 채팅
  @JsonValue('GROUP')
  group,  // 그룹 채팅
}

@JsonSerializable()
class ChatRoom {
  final String id;
  final String name;
  final ChatRoomType type;
  final List<String> memberIds;
  final String? lastMessage;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? lastMessageTime;
  final String? imageUrl;

  ChatRoom({
    required this.id,
    required this.name,
    required this.type,
    required this.memberIds,
    this.lastMessage,
    this.lastMessageTime,
    this.imageUrl,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) => _$ChatRoomFromJson(json);
  Map<String, dynamic> toJson() => _$ChatRoomToJson(this);

  static DateTime? _dateTimeFromJsonNullable(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      return DateTime.parse(value);
    } else if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }

  static dynamic _dateTimeToJsonNullable(DateTime? dateTime) => 
      dateTime?.toIso8601String();
}

