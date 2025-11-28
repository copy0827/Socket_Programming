// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatRoom _$ChatRoomFromJson(Map<String, dynamic> json) => ChatRoom(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$ChatRoomTypeEnumMap, json['type']),
  memberIds: (json['memberIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  lastMessage: json['lastMessage'] as String?,
  lastMessageTime: ChatRoom._dateTimeFromJsonNullable(json['lastMessageTime']),
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$ChatRoomToJson(ChatRoom instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': _$ChatRoomTypeEnumMap[instance.type]!,
  'memberIds': instance.memberIds,
  'lastMessage': instance.lastMessage,
  'lastMessageTime': ChatRoom._dateTimeToJsonNullable(instance.lastMessageTime),
  'imageUrl': instance.imageUrl,
};

const _$ChatRoomTypeEnumMap = {
  ChatRoomType.direct: 'DIRECT',
  ChatRoomType.group: 'GROUP',
};
