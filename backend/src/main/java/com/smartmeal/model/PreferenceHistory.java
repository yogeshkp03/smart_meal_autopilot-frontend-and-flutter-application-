package com.smartmeal.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "preference_history")
public class PreferenceHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long userId;

    @Column(nullable = false)
    private String dietType;

    @Column(nullable = false)
    private Integer calorieLimit;

    @Column(nullable = false)
    private Double budget;

    @Column(nullable = false, updatable = false)
    private LocalDateTime savedAt = LocalDateTime.now();

    // Constructors
    public PreferenceHistory() {}

    public PreferenceHistory(Long userId, String dietType, Integer calorieLimit, Double budget) {
        this.userId = userId;
        this.dietType = dietType;
        this.calorieLimit = calorieLimit;
        this.budget = budget;
        this.savedAt = LocalDateTime.now();
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getDietType() {
        return dietType;
    }

    public void setDietType(String dietType) {
        this.dietType = dietType;
    }

    public Integer getCalorieLimit() {
        return calorieLimit;
    }

    public void setCalorieLimit(Integer calorieLimit) {
        this.calorieLimit = calorieLimit;
    }

    public Double getBudget() {
        return budget;
    }

    public void setBudget(Double budget) {
        this.budget = budget;
    }

    public LocalDateTime getSavedAt() {
        return savedAt;
    }

    public void setSavedAt(LocalDateTime savedAt) {
        this.savedAt = savedAt;
    }
}
