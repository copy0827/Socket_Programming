package com.example.computernetwork.repository;

import com.example.computernetwork.entity.Message;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface MessageRepository extends JpaRepository<Message, Long> {
    List<Message> findByChatroom_RoomIdOrderByCreatedAtAsc(Long roomId);
    
    @Query("SELECT m FROM Message m WHERE m.chatroom.roomId = :roomId AND m.createdAt > :lastReadAt ORDER BY m.createdAt ASC")
    List<Message> findUnreadMessages(@Param("roomId") Long roomId, @Param("lastReadAt") LocalDateTime lastReadAt);
    
    List<Message> findByChatroom_RoomIdAndCreatedAtAfterOrderByCreatedAtAsc(Long roomId, LocalDateTime after);
}






