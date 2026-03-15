package com.smartmeal.dto;

public class LoginRequest {
    private String phoneNumber;
    private String loginMethod; // "OTP" or "PASSWORD"
    private String password;    // Only if loginMethod is PASSWORD

    // Constructors
    public LoginRequest() {}

    public LoginRequest(String phoneNumber, String loginMethod) {
        this.phoneNumber = phoneNumber;
        this.loginMethod = loginMethod;
    }

    // Getters and Setters
    public String getPhoneNumber() {
        return phoneNumber;
    }

    public void setPhoneNumber(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getLoginMethod() {
        return loginMethod;
    }

    public void setLoginMethod(String loginMethod) {
        this.loginMethod = loginMethod;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}
