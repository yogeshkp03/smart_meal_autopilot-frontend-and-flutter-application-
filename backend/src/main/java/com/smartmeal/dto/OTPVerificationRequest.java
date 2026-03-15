package com.smartmeal.dto;

public class OTPVerificationRequest {
    private Long userId;
    private String otpCode;

    // Constructors
    public OTPVerificationRequest() {}

    public OTPVerificationRequest(Long userId, String otpCode) {
        this.userId = userId;
        this.otpCode = otpCode;
    }

    // Getters and Setters
    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getOtpCode() {
        return otpCode;
    }

    public void setOtpCode(String otpCode) {
        this.otpCode = otpCode;
    }
}
