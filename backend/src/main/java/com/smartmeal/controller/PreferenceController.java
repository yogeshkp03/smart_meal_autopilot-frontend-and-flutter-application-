package com.smartmeal.controller;

import java.util.List;
import java.util.Optional;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.smartmeal.model.Preference;
import com.smartmeal.model.PreferenceHistory;
import com.smartmeal.model.User;
import com.smartmeal.repository.PreferenceRepository;
import com.smartmeal.repository.UserRepository;
import com.smartmeal.service.AuthService;
import com.smartmeal.service.PreferenceService;

@RestController
@RequestMapping("/preferences")
public class PreferenceController {

    private final PreferenceRepository preferenceRepository;
    private final PreferenceService preferenceService;
    private final UserRepository userRepository;
    private final AuthService authService;

    public PreferenceController(PreferenceRepository preferenceRepository,
                                PreferenceService preferenceService,
                                UserRepository userRepository,
                                AuthService authService) {
        this.preferenceRepository = preferenceRepository;
        this.preferenceService = preferenceService;
        this.userRepository = userRepository;
        this.authService = authService;
    }

    // Save or update user preference
    @PostMapping("/{userId}")
    public ResponseEntity<?> savePreference(@PathVariable Long userId,
                                            @RequestBody Preference preference) {
        try {
            // Check if user exists and has valid session
            Optional<User> userOptional = userRepository.findById(userId);
            if (userOptional.isEmpty()) {
                return ResponseEntity.status(401).body("User not found");
            }

            User user = userOptional.get();
            if (!authService.isSessionValid(user)) {
                return ResponseEntity.status(401).body("Session expired. Please login again.");
            }

            // Save preference with history
            Preference savedPref = preferenceService.savePreferenceWithHistory(userId, preference);
            return ResponseEntity.ok(savedPref);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error saving preference: " + e.getMessage());
        }
    }

    // Get user preference
    @GetMapping("/{userId}")
    public ResponseEntity<?> getPreference(@PathVariable Long userId) {
        try {
            // Check if user exists and has valid session
            Optional<User> userOptional = userRepository.findById(userId);
            if (userOptional.isEmpty()) {
                return ResponseEntity.status(401).body("User not found");
            }

            User user = userOptional.get();
            if (!authService.isSessionValid(user)) {
                return ResponseEntity.status(401).body("Session expired. Please login again.");
            }

            Optional<Preference> preference = preferenceRepository.findByUserId(userId);
            return ResponseEntity.ok(preference.orElse(null));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error retrieving preference: " + e.getMessage());
        }
    }

    // Get last 5 saved preferences
    @GetMapping("/history/{userId}")
    public ResponseEntity<?> getPreferenceHistory(@PathVariable Long userId) {
        try {
            // Check if user exists and has valid session
            Optional<User> userOptional = userRepository.findById(userId);
            if (userOptional.isEmpty()) {
                return ResponseEntity.status(401).body("User not found");
            }

            User user = userOptional.get();
            if (!authService.isSessionValid(user)) {
                return ResponseEntity.status(401).body("Session expired. Please login again.");
            }

            List<PreferenceHistory> history = preferenceService.getLast5PreferencesForUser(userId);
            return ResponseEntity.ok(history);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error retrieving preference history: " + e.getMessage());
        }
    }
}