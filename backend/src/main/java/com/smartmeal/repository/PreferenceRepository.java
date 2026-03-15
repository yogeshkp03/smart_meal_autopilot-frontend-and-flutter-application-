package com.smartmeal.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.smartmeal.model.Preference;

public interface PreferenceRepository extends JpaRepository<Preference, Long> {

    @Query("SELECT p FROM Preference p WHERE p.userId = :userId")
    Optional<Preference> findByUserId(@Param("userId") Long userId);

}