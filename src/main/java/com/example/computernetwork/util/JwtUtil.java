package com.example.computernetwork.util;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Component
@Slf4j
public class JwtUtil {
    @Value("${jwt.secret}")
    private String secret;
    
    @Value("${jwt.expiration}")
    private Long expiration;
    
    // 초기화 후 검증
    @jakarta.annotation.PostConstruct
    public void init() {
        if (secret == null || secret.trim().isEmpty()) {
            log.error("JWT secret key가 설정되지 않았습니다!");
            throw new IllegalStateException("JWT secret key가 application.properties에 설정되어야 합니다.");
        }
        if (secret.getBytes(StandardCharsets.UTF_8).length < 32) {
            log.error("JWT secret key가 너무 짧습니다. 현재 길이: {} 바이트, 최소 필요: 32 바이트", 
                    secret.getBytes(StandardCharsets.UTF_8).length);
            throw new IllegalStateException("JWT secret key는 최소 32바이트(256비트) 이상이어야 합니다.");
        }
        log.info("JWT Util 초기화 완료. Secret key 길이: {} 바이트, 만료 시간: {} ms", 
                secret.getBytes(StandardCharsets.UTF_8).length, expiration);
    }

    private SecretKey getSigningKey() {
        try {
            byte[] keyBytes = secret.getBytes(StandardCharsets.UTF_8);
            // 최소 256비트(32바이트) 이상 필요
            if (keyBytes.length < 32) {
                log.error("JWT secret key가 너무 짧습니다. 최소 32바이트(256비트)가 필요합니다.");
                throw new IllegalStateException("JWT secret key는 최소 32바이트(256비트) 이상이어야 합니다.");
            }
            return Keys.hmacShaKeyFor(keyBytes);
        } catch (Exception e) {
            log.error("JWT secret key 생성 실패: {}", e.getMessage());
            throw new RuntimeException("JWT secret key 생성 실패: " + e.getMessage(), e);
        }
    }

    public String generateToken(String username) {
        try {
            if (username == null || username.trim().isEmpty()) {
                throw new IllegalArgumentException("username이 null이거나 비어있습니다.");
            }
            
            Date now = new Date();
            Date expiryDate = new Date(now.getTime() + expiration);

            String token = Jwts.builder()
                    .subject(username)
                    .issuedAt(now)
                    .expiration(expiryDate)
                    .signWith(getSigningKey())
                    .compact();
            
            log.debug("JWT 토큰 생성 성공: username={}", username);
            return token;
        } catch (Exception e) {
            log.error("JWT 토큰 생성 실패: username={}, error={}", username, e.getMessage());
            throw new RuntimeException("JWT 토큰 생성 실패: " + e.getMessage(), e);
        }
    }

    public String getUsernameFromToken(String token) {
        Claims claims = Jwts.parser()
                .verifyWith(getSigningKey())
                .build()
                .parseSignedClaims(token)
                .getPayload();
        return claims.getSubject();
    }

    public boolean validateToken(String token) {
        try {
            Jwts.parser()
                    .verifyWith(getSigningKey())
                    .build()
                    .parseSignedClaims(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}





