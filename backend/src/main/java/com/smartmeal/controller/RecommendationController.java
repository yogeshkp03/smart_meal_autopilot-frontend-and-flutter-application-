package com.smartmeal.controller;

import java.util.List;
import java.util.Optional;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.smartmeal.model.MenuItem;
import com.smartmeal.model.User;
import com.smartmeal.repository.UserRepository;
import com.smartmeal.service.AuthService;
import com.smartmeal.service.RecommendationService;

@RestController
@RequestMapping("/recommend")
public class RecommendationController {

    private final RecommendationService recommendationService;
    private final UserRepository userRepository;
    private final AuthService authService;

    public RecommendationController(RecommendationService recommendationService,
                                    UserRepository userRepository,
                                    AuthService authService) {
        this.recommendationService = recommendationService;
        this.userRepository = userRepository;
        this.authService = authService;
    }

    @GetMapping("/{userId}")
    public ResponseEntity<?> recommendAll(@PathVariable Long userId) {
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

            List<MenuItem> recommendations = recommendationService.recommendAll(userId);
            return ResponseEntity.ok(recommendations);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error fetching recommendations: " + e.getMessage());
        }
    }
}