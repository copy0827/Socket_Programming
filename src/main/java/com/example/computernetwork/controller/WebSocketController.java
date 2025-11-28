package com.example.computernetwork.controller;

import com.example.computernetwork.dto.ChatMessage;
import com.example.computernetwork.entity.Message;
import com.example.computernetwork.entity.WhisperMessage;
import com.example.computernetwork.service.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.messaging.simp.SimpMessageHeaderAccessor;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Controller;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Controller
@RequiredArgsConstructor
public class WebSocketController {
    private final ChatService chatService;
    private final SimpMessagingTemplate messagingTemplate;

    @MessageMapping("/chat.sendMessage")
    public void sendMessage(@Payload ChatMessage chatMessage, SimpMessageHeaderAccessor headerAccessor) {
        try {
            Long userId = (Long) headerAccessor.getSessionAttributes().get("userId");
            if (userId == null) {
                messagingTemplate.convertAndSend("/queue/errors/" + headerAccessor.getSessionId(), 
                    createErrorResponse("인증이 필요합니다"));
                return;
            }

            Message message = chatService.sendMessage(chatMessage.getRoomId(), userId, chatMessage.getContent());
            
            ChatMessage response = new ChatMessage();
            response.setType("MESSAGE");
            response.setRoomId(message.getChatroom().getRoomId());
            response.setSenderId(message.getSender().getUserId());
            response.setSenderName(message.getSender().getDisplayName());
            response.setContent(message.getContent());
            response.setTimestamp(message.getCreatedAt().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
            
            // 특정 채팅방의 모든 멤버에게 메시지 전송
            messagingTemplate.convertAndSend("/topic/room/" + message.getChatroom().getRoomId(), response);
        } catch (Exception e) {
            messagingTemplate.convertAndSend("/queue/errors/" + headerAccessor.getSessionId(), 
                createErrorResponse("메시지 전송 실패: " + e.getMessage()));
        }
    }

    @MessageMapping("/chat.addUser")
    public void addUser(@Payload ChatMessage chatMessage, SimpMessageHeaderAccessor headerAccessor) {
        headerAccessor.getSessionAttributes().put("userId", chatMessage.getSenderId());
        headerAccessor.getSessionAttributes().put("username", chatMessage.getSenderName());
        
        chatMessage.setType("JOIN");
        chatMessage.setTimestamp(LocalDateTime.now().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
    }

    @MessageMapping("/chat.sendWhisper")
    public void sendWhisper(@Payload ChatMessage chatMessage, SimpMessageHeaderAccessor headerAccessor) {
        try {
            Long userId = (Long) headerAccessor.getSessionAttributes().get("userId");
            if (userId == null) {
                messagingTemplate.convertAndSend("/queue/errors/" + headerAccessor.getSessionId(), 
                    createErrorResponse("인증이 필요합니다"));
                return;
            }

            WhisperMessage whisperMessage = chatService.sendWhisper(
                chatMessage.getWhisperId(), 
                userId, 
                chatMessage.getContent()
            );
            
            ChatMessage response = new ChatMessage();
            response.setType("WHISPER");
            response.setWhisperId(whisperMessage.getWhisper().getWhisperroomId());
            response.setSenderId(whisperMessage.getSender().getUserId());
            response.setSenderName(whisperMessage.getSender().getDisplayName());
            response.setContent(whisperMessage.getContent());
            response.setTimestamp(whisperMessage.getCreatedAt().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
            
            // 특정 귓말의 모든 멤버에게 메시지 전송
            messagingTemplate.convertAndSend("/queue/whisper/" + whisperMessage.getWhisper().getWhisperroomId(), response);
        } catch (Exception e) {
            messagingTemplate.convertAndSend("/queue/errors/" + headerAccessor.getSessionId(), 
                createErrorResponse("귓말 전송 실패: " + e.getMessage()));
        }
    }

    private ChatMessage createErrorResponse(String errorMessage) {
        ChatMessage error = new ChatMessage();
        error.setType("ERROR");
        error.setContent(errorMessage);
        error.setTimestamp(LocalDateTime.now().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME));
        return error;
    }
}

