package com.example.computernetwork.controller;

import com.example.computernetwork.dto.ApiResponse;
import com.example.computernetwork.dto.AuthResponse;
import com.example.computernetwork.dto.ErrorResponse;
import com.example.computernetwork.dto.LoginRequest;
import com.example.computernetwork.dto.RegisterRequest;
import com.example.computernetwork.service.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@CrossOrigin(origins = "*", maxAge = 3600)
@Slf4j
public class AuthController {
    private final AuthService authService;

    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> register(@Valid @RequestBody RegisterRequest request) {
        try {
            AuthResponse response = authService.register(request);
            
            // 토큰 확인 로그
            if (response.getToken() == null || response.getToken().isEmpty()) {
                log.error("회원가입 실패: 토큰이 생성되지 않았습니다. username={}", request.getUsername());
                Map<String, Object> error = new HashMap<>();
                error.put("success", false);
                error.put("error", "토큰 생성에 실패했습니다");
                error.put("message", "토큰 생성에 실패했습니다");
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
            }
            
            log.info("회원가입 성공: username={}, token 존재={}", request.getUsername(), !response.getToken().isEmpty());
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", "회원가입이 완료되었습니다");
            result.put("data", response);
            return ResponseEntity.ok(result);
        } catch (RuntimeException e) {
            log.error("회원가입 실패: {}", e.getMessage(), e);
            Map<String, Object> error = new HashMap<>();
            error.put("success", false);
            error.put("error", e.getMessage());
            error.put("message", e.getMessage());
            return ResponseEntity.badRequest().body(error);
        }
    }

    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        try {
            AuthResponse response = authService.login(request);
            
            // 토큰 확인 로그
            if (response.getToken() == null || response.getToken().isEmpty()) {
                log.error("로그인 실패: 토큰이 생성되지 않았습니다. email={}", request.getEmail());
                Map<String, Object> error = new HashMap<>();
                error.put("success", false);
                error.put("error", "토큰 생성에 실패했습니다");
                error.put("message", "토큰 생성에 실패했습니다");
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
            }
            
            log.info("로그인 성공: email={}, token 존재={}", request.getEmail(), !response.getToken().isEmpty());
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", "로그인에 성공했습니다");
            result.put("data", response);
            return ResponseEntity.ok(result);
        } catch (RuntimeException e) {
            log.error("로그인 실패: email={}, error={}", request.getEmail(), e.getMessage(), e);
            Map<String, Object> error = new HashMap<>();
            error.put("success", false);
            error.put("error", e.getMessage());
            error.put("message", e.getMessage());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(error);
        }
    }
}


