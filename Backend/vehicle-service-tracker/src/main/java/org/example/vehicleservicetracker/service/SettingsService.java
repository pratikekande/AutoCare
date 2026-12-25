package org.example.vehicleservicetracker.service;

import org.example.vehicleservicetracker.dto.SetupRequest;
import org.example.vehicleservicetracker.entity.Role;
import org.example.vehicleservicetracker.entity.ShopSettings;
import org.example.vehicleservicetracker.entity.User;
import org.example.vehicleservicetracker.repository.ShopSettingsRepository;
import org.example.vehicleservicetracker.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class SettingsService {

    private final ShopSettingsRepository settingsRepository;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public SettingsService(ShopSettingsRepository settingsRepository,
                           UserRepository userRepository,
                           PasswordEncoder passwordEncoder) {
        this.settingsRepository = settingsRepository;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public String getShopName() {
        return settingsRepository.findById(1L)
                .map(ShopSettings::getShopName)
                .orElse("Service Center");
    }

    public boolean isSetupRequired() {
        return !userRepository.existsByRole(Role.ADMIN);
    }

    @Transactional
    public void completeSetup(SetupRequest request) {
        // Public endpoint: without this check anyone could create another admin.
        if (!isSetupRequired()) {
            throw new IllegalArgumentException("Setup is already complete");
        }

        ShopSettings settings = settingsRepository.findById(1L).orElseGet(ShopSettings::new);
        settings.setShopName(request.shopName().trim());
        settingsRepository.save(settings);

        User admin = new User();
        admin.setName("Admin");
        admin.setUsername(request.username().trim());
        admin.setPasswordHash(passwordEncoder.encode(request.password()));
        admin.setRole(Role.ADMIN);
        userRepository.save(admin);
    }
}
