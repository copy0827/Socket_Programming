package com.example.computernetwork.service;

import com.example.computernetwork.dto.MessageDto;
import com.example.computernetwork.entity.*;
import com.example.computernetwork.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ChatService {
    private final ChatroomRepository chatroomRepository;
    private final ChatroomMemberRepository chatroomMemberRepository;
    private final MessageRepository messageRepository;
    private final UserRepository userRepository;
    private final WhisperRepository whisperRepository;
    private final WhisperMemberRepository whisperMemberRepository;
    private final WhisperMessageRepository whisperMessageRepository;

    @Transactional
    public Chatroom createChatroom(String roomName, Long userId, Boolean isGroup) {
        Chatroom chatroom = Chatroom.builder()
                .roomName(roomName)
                .isGroup(isGroup != null ? isGroup : false)
                .build();
        chatroom = chatroomRepository.save(chatroom);

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다"));

        ChatroomMember member = ChatroomMember.builder()
                .chatroom(chatroom)
                .user(user)
                .build();
        chatroomMemberRepository.save(member);

        return chatroom;
    }

    @Transactional
    public void addUserToChatroom(Long roomId, Long userId) {
        if (chatroomMemberRepository.existsByChatroom_RoomIdAndUser_UserId(roomId, userId)) {
            throw new RuntimeException("이미 채팅방에 참여하고 있습니다");
        }

        Chatroom chatroom = chatroomRepository.findById(roomId)
                .orElseThrow(() -> new RuntimeException("채팅방을 찾을 수 없습니다"));

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다"));

        ChatroomMember member = ChatroomMember.builder()
                .chatroom(chatroom)
                .user(user)
                .build();
        chatroomMemberRepository.save(member);
    }

    @Transactional
    public Message sendMessage(Long roomId, Long userId, String content) {
        Chatroom chatroom = chatroomRepository.findById(roomId)
                .orElseThrow(() -> new RuntimeException("채팅방을 찾을 수 없습니다"));

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다"));

        if (!chatroomMemberRepository.existsByChatroom_RoomIdAndUser_UserId(roomId, userId)) {
            throw new RuntimeException("채팅방에 참여하지 않은 사용자입니다");
        }

        Message message = Message.builder()
                .chatroom(chatroom)
                .sender(user)
                .content(content)
                .build();

        return messageRepository.save(message);
    }

    @Transactional(readOnly = true)
    public List<MessageDto> getMessages(Long roomId, Long userId) {
        if (!chatroomMemberRepository.existsByChatroom_RoomIdAndUser_UserId(roomId, userId)) {
            throw new RuntimeException("채팅방에 참여하지 않은 사용자입니다");
        }

        return messageRepository.findByChatroom_RoomIdOrderByCreatedAtAsc(roomId).stream()
                .map(message -> MessageDto.builder()
                        .id(message.getMessageId())
                        .roomId(message.getChatroom().getRoomId())
                        .senderId(message.getSender().getUserId())
                        .senderName(message.getSender().getDisplayName())
                        .content(message.getContent())
                        .createdAt(message.getCreatedAt())
                        .build())
                .collect(Collectors.toList());
    }

    @Transactional
    public void updateLastReadAt(Long roomId, Long userId) {
        ChatroomMember member = chatroomMemberRepository
                .findByChatroom_RoomIdAndUser_UserId(roomId, userId)
                .orElseThrow(() -> new RuntimeException("채팅방 멤버를 찾을 수 없습니다"));

        member.setLastReadAt(LocalDateTime.now());
        chatroomMemberRepository.save(member);
    }

    @Transactional(readOnly = true)
    public List<MessageDto> getUnreadMessages(Long roomId, Long userId) {
        ChatroomMember member = chatroomMemberRepository
                .findByChatroom_RoomIdAndUser_UserId(roomId, userId)
                .orElseThrow(() -> new RuntimeException("채팅방 멤버를 찾을 수 없습니다"));

        LocalDateTime lastReadAt = member.getLastReadAt();
        List<Message> unreadMessages = messageRepository.findUnreadMessages(roomId, lastReadAt);

        return unreadMessages.stream()
                .map(message -> MessageDto.builder()
                        .id(message.getMessageId())
                        .roomId(message.getChatroom().getRoomId())
                        .senderId(message.getSender().getUserId())
                        .senderName(message.getSender().getDisplayName())
                        .content(message.getContent())
                        .createdAt(message.getCreatedAt())
                        .build())
                .collect(Collectors.toList());
    }

    // Whisper 관련 메서드
    @Transactional
    public Whisper getOrCreateWhisper(Long userId1, Long userId2) {
        // 기존 Whisper가 있는지 확인
        return whisperMemberRepository.findWhisperBetweenUsers(userId1, userId2)
                .orElseGet(() -> createWhisper(userId1, userId2));
    }

    @Transactional
    public Whisper createWhisper(Long userId1, Long userId2) {
        User user1 = userRepository.findById(userId1)
                .orElseThrow(() -> new RuntimeException("사용자1을 찾을 수 없습니다"));
        User user2 = userRepository.findById(userId2)
                .orElseThrow(() -> new RuntimeException("사용자2를 찾을 수 없습니다"));

        String whisperroomName = user1.getDisplayName() + " & " + user2.getDisplayName();
        Whisper whisper = Whisper.builder()
                .whisperroomName(whisperroomName)
                .build();
        whisper = whisperRepository.save(whisper);

        WhisperMember member1 = WhisperMember.builder()
                .whisper(whisper)
                .user(user1)
                .build();
        WhisperMember member2 = WhisperMember.builder()
                .whisper(whisper)
                .user(user2)
                .build();

        whisperMemberRepository.save(member1);
        whisperMemberRepository.save(member2);

        return whisper;
    }

    @Transactional
    public WhisperMessage sendWhisper(Long whisperroomId, Long userId, String content) {
        Whisper whisper = whisperRepository.findById(whisperroomId)
                .orElseThrow(() -> new RuntimeException("귓말을 찾을 수 없습니다"));

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다"));

        if (!whisperMemberRepository.existsByWhisper_WhisperroomIdAndUser_UserId(whisperroomId, userId)) {
            throw new RuntimeException("귓말에 참여하지 않은 사용자입니다");
        }

        WhisperMessage whisperMessage = WhisperMessage.builder()
                .whisper(whisper)
                .sender(user)
                .content(content)
                .isDeleted(false)
                .build();

        return whisperMessageRepository.save(whisperMessage);
    }

    @Transactional(readOnly = true)
    public List<MessageDto> getWhisperMessages(Long whisperroomId, Long userId) {
        if (!whisperMemberRepository.existsByWhisper_WhisperroomIdAndUser_UserId(whisperroomId, userId)) {
            throw new RuntimeException("귓말에 참여하지 않은 사용자입니다");
        }

        return whisperMessageRepository.findByWhisper_WhisperroomIdAndIsDeletedFalseOrderByCreatedAtAsc(whisperroomId).stream()
                .map(whisperMessage -> MessageDto.builder()
                        .id(whisperMessage.getWhisperMessageId())
                        .senderId(whisperMessage.getSender().getUserId())
                        .senderName(whisperMessage.getSender().getDisplayName())
                        .content(whisperMessage.getContent())
                        .createdAt(whisperMessage.getCreatedAt())
                        .build())
                .collect(Collectors.toList());
    }

    @Transactional
    public void updateWhisperLastReadAt(Long whisperroomId, Long userId) {
        WhisperMember member = whisperMemberRepository
                .findByWhisper_WhisperroomIdAndUser_UserId(whisperroomId, userId)
                .orElseThrow(() -> new RuntimeException("귓말 멤버를 찾을 수 없습니다"));

        member.setLastReadAt(LocalDateTime.now());
        whisperMemberRepository.save(member);
    }
}
