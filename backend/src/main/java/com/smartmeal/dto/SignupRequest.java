package com.smartmeal.dto;

public class SignupRequest {
    private String name;
    private String email;
    private String phoneNumber;
    private String loginMethod; // "OTP" or "PASSWORD"
    private String password;    // Only if loginMethod is PASSWORD

    // Constructors
    public SignupRequest() {}

    public SignupRequest(String name, String email, String phoneNumber, String loginMethod) {
        this.name = name;
        this.email = email;
        this.phoneNumber = phoneNumber;
        this.loginMethod = loginMethod;
    }

    // Getters and Setters
    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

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
