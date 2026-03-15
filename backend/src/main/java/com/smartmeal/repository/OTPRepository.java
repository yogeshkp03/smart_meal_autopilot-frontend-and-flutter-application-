package com.smartmeal.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.smartmeal.model.OTP;
import java.util.Optional;

public interface OTPRepository extends JpaRepository<OTP, Long> {

    @Query("SELECT o FROM OTP o WHERE o.userId = :userId ORDER BY o.createdAt DESC LIMIT 1")
    Optional<OTP> findLatestOTPByUserId(@Param("userId") Long userId);

    @Query("SELECT o FROM OTP o WHERE o.userId = :userId AND o.otpCode = :otpCode")
    Optional<OTP> findByUserIdAndOtpCode(@Param("userId") Long userId, @Param("otpCode") String otpCode);
}
