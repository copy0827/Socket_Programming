package com.example.computernetwork.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.filter.CorsFilter;

import java.util.Arrays;
import java.util.List;

@Configuration
public class CorsConfig {

    @Bean
    public CorsFilter corsFilter() {
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        CorsConfiguration config = new CorsConfiguration();
        
        // 모든 오리진 허용 (개발용 - 프로덕션에서는 특정 도메인만 허용)
        config.setAllowedOrigins(Arrays.asList("*"));
        
        // 모든 HTTP 메서드 허용
        config.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "DELETE", "OPTIONS", "PATCH"));
        
        // 모든 헤더 허용
        config.setAllowedHeaders(Arrays.asList("*"));
        
        // 인증 정보 허용 (JWT 토큰 전송용)
        // credentials가 true일 때는 특정 오리진만 허용해야 하지만, 
        // 개발 환경에서는 "*" 사용을 위해 false로 설정
        config.setAllowCredentials(false);
        
        // 캐시 시간
        config.setMaxAge(3600L);
        
        // 모든 경로에 적용
        source.registerCorsConfiguration("/**", config);
        
        return new CorsFilter(source);
    }
}

