package com.example.computernetwork.service;

import com.example.computernetwork.dto.AuthResponse;
import com.example.computernetwork.dto.LoginRequest;
import com.example.computernetwork.dto.RegisterRequest;
import com.example.computernetwork.entity.User;
import com.example.computernetwork.repository.UserRepository;
import com.example.computernetwork.util.JwtUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        // 중복 체크
        if (userRepository.existsByUserName(request.getUsername())) {
            throw new RuntimeException("이미 존재하는 아이디입니다");
        }
        
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("이미 존재하는 이메일입니다");
        }

        // 비밀번호 암호화
        String encodedPassword = passwordEncoder.encode(request.getPassword());

        // 닉네임이 없으면 아이디를 기본값으로 사용
        String displayName = request.getDisplayName();
        if (displayName == null || displayName.trim().isEmpty()) {
            displayName = request.getUsername();
        }

        // 사용자 생성
        User user = User.builder()
                .userName(request.getUsername())
                .passwordHash(encodedPassword)
                .email(request.getEmail())
                .displayName(displayName)
                .build();

        user = userRepository.save(user);

        // JWT 토큰 생성
        String token = jwtUtil.generateToken(user.getUserName());
        
        // 토큰이 null이면 에러
        if (token == null || token.trim().isEmpty()) {
            throw new RuntimeException("토큰 생성에 실패했습니다");
        }

        return new AuthResponse(token, user.getUserName(), user.getDisplayName(), user.getEmail());
    }

    public AuthResponse login(LoginRequest request) {
        String email = request.getEmail().trim().toLowerCase();
        
        // 이메일로 사용자 찾기
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("이메일 또는 비밀번호가 일치하지 않습니다"));

        // 비밀번호 검증
        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new RuntimeException("이메일 또는 비밀번호가 일치하지 않습니다");
        }

        String token = jwtUtil.generateToken(user.getUserName());
        
        // 토큰이 null이면 에러
        if (token == null || token.trim().isEmpty()) {
            throw new RuntimeException("토큰 생성에 실패했습니다");
        }

        // displayName이 null이거나 비어있으면 username 사용
        String displayName = user.getDisplayName();
        if (displayName == null || displayName.trim().isEmpty()) {
            displayName = user.getUserName();
        }

        return new AuthResponse(token, user.getUserName(), displayName, user.getEmail());
    }
}

