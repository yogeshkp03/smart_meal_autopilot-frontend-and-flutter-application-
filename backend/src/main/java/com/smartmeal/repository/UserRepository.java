package com.smartmeal.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.smartmeal.model.User;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByPhoneNumber(String phoneNumber);

    Optional<User> findByEmail(String email);

    Optional<User> findByPhoneNumberAndIsActive(String phoneNumber, Boolean isActive);
}