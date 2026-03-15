package com.smartmeal.service;

import com.smartmeal.model.OTP;
import com.smartmeal.model.User;
import com.smartmeal.repository.OTPRepository;
import com.smartmeal.repository.UserRepository;
import org.springframework.stereotype.Service;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.Random;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final OTPRepository otpRepository;

    public AuthService(UserRepository userRepository, OTPRepository otpRepository) {
        this.userRepository = userRepository;
        this.otpRepository = otpRepository;
    }

    // ========== OTP METHODS ==========

    /**
     * Generate and send OTP (mocked)
     */
    public String generateAndSendOTP(Long userId) {
        String otpCode = String.format("%06d", new Random().nextInt(1000000));
        LocalDateTime expiryTime = LocalDateTime.now().plusMinutes(10);

        OTP otp = new OTP(userId, otpCode, expiryTime);
        otpRepository.save(otp);

        // Mock: Print to console instead of sending SMS
        System.out.println("═══════════════════════════════════════════════");
        System.out.println("📱 OTP for User ID " + userId + ": " + otpCode);
        System.out.println("⏰ Expires in 10 minutes");
        System.out.println("═══════════════════════════════════════════════");

        return "OTP sent successfully";
    }

    /**
     * Verify OTP
     */
    public Boolean verifyOTP(Long userId, String otpCode) {
        Optional<OTP> otpOptional = otpRepository.findByUserIdAndOtpCode(userId, otpCode);

        if (otpOptional.isEmpty()) {
            return false;
        }

        OTP otp = otpOptional.get();

        // Check if OTP is expired
        if (LocalDateTime.now().isAfter(otp.getExpiryTime())) {
            return false;
        }

        // Mark OTP as verified
        otp.setIsVerified(true);
        otpRepository.save(otp);

        return true;
    }

    // ========== PASSWORD METHODS ==========

    /**
     * Hash password (simple implementation - use BCrypt in production)
     */
    public String hashPassword(String password) {
        // In production, use BCrypt: BCryptPasswordEncoder encoder = new BCryptPasswordEncoder()
        // For now, simple hash
        return Integer.toHexString(password.hashCode());
    }

    /**
     * Verify password
     */
    public Boolean verifyPassword(String rawPassword, String hashedPassword) {
        return hashPassword(rawPassword).equals(hashedPassword);
    }

    // ========== SESSION METHODS ==========

    /**
     * Update session expiry (15 days)
     */
    public void updateSessionExpiry(User user) {
        LocalDateTime expiryTime = LocalDateTime.now().plusDays(15);
        user.setSessionExpiryTime(expiryTime);
        user.setLastLogin(LocalDateTime.now());
        userRepository.save(user);
    }

    /**
     * Check if session is valid
     */
    public Boolean isSessionValid(User user) {
        if (user.getSessionExpiryTime() == null) {
            return false;
        }
        return LocalDateTime.now().isBefore(user.getSessionExpiryTime());
    }

    // ========== USER SIGNUP ==========

    /**
     * Register new user (OTP method)
     */
    public User signupWithOTP(String name, String email, String phoneNumber) {
        // Check if user already exists
        if (userRepository.findByPhoneNumber(phoneNumber).isPresent()) {
            throw new RuntimeException("Phone number already registered");
        }

        // Create new user
        User user = new User(name, email, phoneNumber);
        user.setLoginMethod("OTP");
        User savedUser = userRepository.save(user);

        // Generate and send OTP
        generateAndSendOTP(savedUser.getId());

        return savedUser;
    }

    /**
     * Register new user (Password method)
     */
    public User signupWithPassword(String name, String email, String phoneNumber, String password) {
        // Check if user already exists
        if (userRepository.findByPhoneNumber(phoneNumber).isPresent()) {
            throw new RuntimeException("Phone number already registered");
        }

        // Create new user
        User user = new User(name, email, phoneNumber);
        user.setPassword(hashPassword(password));
        user.setLoginMethod("PASSWORD");
        return userRepository.save(user);
    }

    // ========== USER LOGIN ==========

    /**
     * Login with OTP
     */
    public User loginWithOTP(String phoneNumber) {
        Optional<User> userOptional = userRepository.findByPhoneNumber(phoneNumber);

        if (userOptional.isEmpty()) {
            throw new RuntimeException("User not found");
        }

        User user = userOptional.get();

        // Generate and send OTP
        generateAndSendOTP(user.getId());

        return user;
    }

    /**
     * Verify OTP login
     */
    public User verifyOTPLogin(Long userId, String otpCode) {
        Optional<User> userOptional = userRepository.findById(userId);

        if (userOptional.isEmpty()) {
            throw new RuntimeException("User not found");
        }

        if (!verifyOTP(userId, otpCode)) {
            throw new RuntimeException("Invalid OTP");
        }

        User user = userOptional.get();
        updateSessionExpiry(user);

        return user;
    }

    /**
     * Login with password
     */
    public User loginWithPassword(String phoneNumber, String password) {
        Optional<User> userOptional = userRepository.findByPhoneNumber(phoneNumber);

        if (userOptional.isEmpty()) {
            throw new RuntimeException("User not found");
        }

        User user = userOptional.get();

        if (!verifyPassword(password, user.getPassword())) {
            throw new RuntimeException("Invalid password");
        }

        updateSessionExpiry(user);
        return user;
    }

    // ========== LOGOUT ==========

    public void logout(Long userId) {
        Optional<User> userOptional = userRepository.findById(userId);
        if (userOptional.isPresent()) {
            User user = userOptional.get();
            user.setSessionExpiryTime(LocalDateTime.now());
            userRepository.save(user);
        }
    }
}
