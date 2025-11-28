package com.example.computernetwork.repository;

import com.example.computernetwork.entity.ChatroomMember;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ChatroomMemberRepository extends JpaRepository<ChatroomMember, Long> {
    Optional<ChatroomMember> findByChatroom_RoomIdAndUser_UserId(Long roomId, Long userId);
    List<ChatroomMember> findByUser_UserId(Long userId);
    List<ChatroomMember> findByChatroom_RoomId(Long roomId);
    boolean existsByChatroom_RoomIdAndUser_UserId(Long roomId, Long userId);
}

