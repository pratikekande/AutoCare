package org.example.vehicleservicetracker.controller;

import jakarta.validation.Valid;
import org.example.vehicleservicetracker.dto.SetupRequest;
import org.example.vehicleservicetracker.service.SettingsService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/setup")
public class SetupController {

    private final SettingsService settingsService;

    public SetupController(SettingsService settingsService) {
        this.settingsService = settingsService;
    }

    @GetMapping("/status")
    public Map<String, Boolean> status() {
        return Map.of("setupRequired", settingsService.isSetupRequired());
    }

    // synchronized: two requests at once must not both create an admin
    @PostMapping
    public synchronized ResponseEntity<Void> setup(@Valid @RequestBody SetupRequest request) {
        settingsService.completeSetup(request);
        return ResponseEntity.noContent().build();
    }
}
