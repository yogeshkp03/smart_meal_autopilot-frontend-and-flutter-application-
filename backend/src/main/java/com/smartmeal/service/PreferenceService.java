package main.java.com.smartmeal.service;

import com.smartmeal.model.Preference;
import com.smartmeal.model.PreferenceHistory;
import com.smartmeal.repository.PreferenceHistoryRepository;
import com.smartmeal.repository.PreferenceRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PreferenceService {

    private final PreferenceRepository preferenceRepository;
    private final PreferenceHistoryRepository preferenceHistoryRepository;

    public PreferenceService(PreferenceRepository preferenceRepository, 
                            PreferenceHistoryRepository preferenceHistoryRepository) {
        this.preferenceRepository = preferenceRepository;
        this.preferenceHistoryRepository = preferenceHistoryRepository;
    }

    /**
     * Save preference and add to history (keeps only last 5)
     */
    public Preference savePreferenceWithHistory(Long userId, Preference preference) {
        // Set user ID
        preference.setUserId(userId);
        
        // Save the preference
        Preference savedPref = preferenceRepository.save(preference);

        // Add to preference history
        PreferenceHistory history = new PreferenceHistory(
            userId,
            preference.getDietType(),
            preference.getCalorieLimit(),
            preference.getBudget()
        );
        preferenceHistoryRepository.save(history);

        // Keep only last 5 preferences in history
        List<PreferenceHistory> allHistory = preferenceHistoryRepository.findLast5PreferencesByUserId(userId);
        
        if (allHistory.size() > 5) {
            // Delete oldest ones (those beyond the 5th entry)
            for (int i = 5; i < allHistory.size(); i++) {
                preferenceHistoryRepository.deleteById(allHistory.get(i).getId());
            }
        }

        return savedPref;
    }

    /**
     * Get last 5 saved preferences for a user
     */
    public List<PreferenceHistory> getLast5PreferencesForUser(Long userId) {
        return preferenceHistoryRepository.findLast5PreferencesByUserId(userId);
    }
}
