// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  id: json['id'] as String,
  senderId: json['senderId'] as String,
  senderName: json['senderName'] as String,
  content: json['content'] as String,
  timestamp: ChatMessage._dateTimeFromJson(json['timestamp']),
  type:
      $enumDecodeNullable(_$MessageTypeEnumMap, json['type']) ??
      MessageType.text,
  whisperTargetId: json['whisperTargetId'] as String?,
);

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'senderId': instance.senderId,
      'senderName': instance.senderName,
      'content': instance.content,
      'timestamp': ChatMessage._dateTimeToJson(instance.timestamp),
      'type': _$MessageTypeEnumMap[instance.type]!,
      'whisperTargetId': instance.whisperTargetId,
    };

const _$MessageTypeEnumMap = {
  MessageType.text: 'TEXT',
  MessageType.whisper: 'WHISPER',
};
