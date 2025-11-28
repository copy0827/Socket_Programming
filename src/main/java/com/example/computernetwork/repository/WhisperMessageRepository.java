package com.example.computernetwork.repository;

import com.example.computernetwork.entity.WhisperMessage;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface WhisperMessageRepository extends JpaRepository<WhisperMessage, Long> {
    List<WhisperMessage> findByWhisper_WhisperroomIdAndIsDeletedFalseOrderByCreatedAtAsc(Long whisperroomId);
    
    @Query("SELECT wm FROM WhisperMessage wm WHERE wm.whisper.whisperroomId = :whisperroomId AND wm.createdAt > :lastReadAt AND wm.isDeleted = false ORDER BY wm.createdAt ASC")
    List<WhisperMessage> findUnreadWhisperMessages(@Param("whisperroomId") Long whisperroomId, @Param("lastReadAt") LocalDateTime lastReadAt);
}

