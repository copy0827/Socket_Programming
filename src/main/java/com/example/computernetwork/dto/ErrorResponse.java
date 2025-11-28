package com.example.computernetwork.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ErrorResponse {
    private boolean success = false;
    private String error;
    private String message;
    
    public ErrorResponse(String error) {
        this.success = false;
        this.error = error;
        this.message = error;
    }
    
    public ErrorResponse(String error, String message) {
        this.success = false;
        this.error = error;
        this.message = message;
    }
}




