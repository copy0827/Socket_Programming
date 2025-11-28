package com.example.computernetwork.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "Whispers")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Whisper {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "whisperroom_id")
    private Long whisperroomId;

    @Column(name = "whisperroom_name", nullable = false, length = 100)
    private String whisperroomName;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @OneToMany(mappedBy = "whisper", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<WhisperMember> members = new ArrayList<>();

    @OneToMany(mappedBy = "whisper", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<WhisperMessage> messages = new ArrayList<>();

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) {
            createdAt = LocalDateTime.now();
        }
    }
}

