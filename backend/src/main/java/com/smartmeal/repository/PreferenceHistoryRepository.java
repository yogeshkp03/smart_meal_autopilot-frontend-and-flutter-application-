package com.smartmeal.repository;

import com.smartmeal.model.PreferenceHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface PreferenceHistoryRepository extends JpaRepository<PreferenceHistory, Long> {

    @Query("SELECT ph FROM PreferenceHistory ph WHERE ph.userId = :userId ORDER BY ph.savedAt DESC LIMIT 5")
    List<PreferenceHistory> findLast5PreferencesByUserId(@Param("userId") Long userId);
}
