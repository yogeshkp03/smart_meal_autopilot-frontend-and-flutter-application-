package com.smartmeal.controller;

import com.smartmeal.dto.AuthResponse;
import com.smartmeal.dto.LoginRequest;
import com.smartmeal.dto.OTPVerificationRequest;
import com.smartmeal.dto.SignupRequest;
import com.smartmeal.model.User;
import com.smartmeal.service.AuthService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    // ========== SIGNUP ==========

    @PostMapping("/signup")
    public ResponseEntity<AuthResponse> signup(@RequestBody SignupRequest request) {
        try {
            User user;

            if ("OTP".equalsIgnoreCase(request.getLoginMethod())) {
                user = authService.signupWithOTP(request.getName(), request.getEmail(), request.getPhoneNumber());
                return ResponseEntity.ok(new AuthResponse(user, "Sign up successful. OTP sent to your phone.", true));
            } else if ("PASSWORD".equalsIgnoreCase(request.getLoginMethod())) {
                user = authService.signupWithPassword(request.getName(), request.getEmail(), request.getPhoneNumber(), request.getPassword());
                return ResponseEntity.ok(new AuthResponse(user, "Sign up successful. You can now login.", true));
            } else {
                return ResponseEntity.badRequest().body(new AuthResponse(null, "Invalid login method", false));
            }
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new AuthResponse(null, e.getMessage(), false));
        }
    }

    // ========== LOGIN ==========

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@RequestBody LoginRequest request) {
        try {
            if ("OTP".equalsIgnoreCase(request.getLoginMethod())) {
                User user = authService.loginWithOTP(request.getPhoneNumber());
                return ResponseEntity.ok(new AuthResponse(user, "OTP sent to your phone. Verify to login.", true));
            } else if ("PASSWORD".equalsIgnoreCase(request.getLoginMethod())) {
                User user = authService.loginWithPassword(request.getPhoneNumber(), request.getPassword());
                return ResponseEntity.ok(new AuthResponse(user, "Login successful", true));
            } else {
                return ResponseEntity.badRequest().body(new AuthResponse(null, "Invalid login method", false));
            }
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new AuthResponse(null, e.getMessage(), false));
        }
    }

    // ========== VERIFY OTP ==========

    @PostMapping("/verify-otp")
    public ResponseEntity<AuthResponse> verifyOTP(@RequestBody OTPVerificationRequest request) {
        try {
            User user = authService.verifyOTPLogin(request.getUserId(), request.getOtpCode());
            return ResponseEntity.ok(new AuthResponse(user, "OTP verified. Login successful", true));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new AuthResponse(null, e.getMessage(), false));
        }
    }

    // ========== LOGOUT ==========

    @PostMapping("/logout/{userId}")
    public ResponseEntity<String> logout(@PathVariable Long userId) {
        try {
            authService.logout(userId);
            return ResponseEntity.ok("Logged out successfully");
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Logout failed: " + e.getMessage());
        }
    }
}
