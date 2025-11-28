package com.example.computernetwork.repository;

import com.example.computernetwork.entity.WhisperMember;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface WhisperMemberRepository extends JpaRepository<WhisperMember, Long> {
    Optional<WhisperMember> findByWhisper_WhisperroomIdAndUser_UserId(Long whisperroomId, Long userId);
    List<WhisperMember> findByUser_UserId(Long userId);
    List<WhisperMember> findByWhisper_WhisperroomId(Long whisperroomId);
    boolean existsByWhisper_WhisperroomIdAndUser_UserId(Long whisperroomId, Long userId);
    
    @Query("SELECT wm1.whisper FROM WhisperMember wm1 " +
           "WHERE wm1.user.userId = :userId1 " +
           "AND EXISTS (SELECT wm2 FROM WhisperMember wm2 " +
           "WHERE wm2.whisper = wm1.whisper AND wm2.user.userId = :userId2)")
    Optional<com.example.computernetwork.entity.Whisper> findWhisperBetweenUsers(@Param("userId1") Long userId1, @Param("userId2") Long userId2);
}

