package com.example.computernetwork.controller;

import com.example.computernetwork.dto.MessageDto;
import com.example.computernetwork.service.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/chat")
@RequiredArgsConstructor
@CrossOrigin(origins = "*", maxAge = 3600)
public class ChatController {
    private final ChatService chatService;

    @PostMapping("/rooms")
    public ResponseEntity<?> createChatroom(@RequestBody Map<String, Object> request, @RequestAttribute Long userId) {
        try {
            String roomName = (String) request.get("roomName");
            Boolean isGroup = request.get("isGroup") != null ? (Boolean) request.get("isGroup") : false;
            return ResponseEntity.ok(chatService.createChatroom(roomName, userId, isGroup));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/rooms/{roomId}/join")
    public ResponseEntity<?> joinChatroom(@PathVariable Long roomId, @RequestAttribute Long userId) {
        try {
            chatService.addUserToChatroom(roomId, userId);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/rooms/{roomId}/messages")
    public ResponseEntity<?> getMessages(@PathVariable Long roomId, @RequestAttribute Long userId) {
        try {
            List<MessageDto> messages = chatService.getMessages(roomId, userId);
            return ResponseEntity.ok(messages);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/rooms/{roomId}/read")
    public ResponseEntity<?> markAsRead(@PathVariable Long roomId, @RequestAttribute Long userId) {
        try {
            chatService.updateLastReadAt(roomId, userId);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/rooms/{roomId}/unread")
    public ResponseEntity<?> getUnreadMessages(@PathVariable Long roomId, @RequestAttribute Long userId) {
        try {
            List<MessageDto> messages = chatService.getUnreadMessages(roomId, userId);
            return ResponseEntity.ok(messages);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    // Whisper 관련 API
    @PostMapping("/whisper")
    public ResponseEntity<?> getOrCreateWhisper(@RequestBody Map<String, Long> request, @RequestAttribute Long userId) {
        try {
            Long targetUserId = request.get("targetUserId");
            return ResponseEntity.ok(chatService.getOrCreateWhisper(userId, targetUserId));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/whisper/{whisperroomId}/messages")
    public ResponseEntity<?> getWhisperMessages(@PathVariable Long whisperroomId, @RequestAttribute Long userId) {
        try {
            List<MessageDto> messages = chatService.getWhisperMessages(whisperroomId, userId);
            return ResponseEntity.ok(messages);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PostMapping("/whisper/{whisperroomId}/read")
    public ResponseEntity<?> markWhisperAsRead(@PathVariable Long whisperroomId, @RequestAttribute Long userId) {
        try {
            chatService.updateWhisperLastReadAt(whisperroomId, userId);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}

