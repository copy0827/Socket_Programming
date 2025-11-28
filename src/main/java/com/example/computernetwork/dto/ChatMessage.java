package com.example.computernetwork.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ChatMessage {
    private String type; // MESSAGE, JOIN, LEAVE
    private Long roomId;
    private Long whisperId;
    private Long senderId;
    private String senderName;
    private String content;
    private String timestamp;
}






