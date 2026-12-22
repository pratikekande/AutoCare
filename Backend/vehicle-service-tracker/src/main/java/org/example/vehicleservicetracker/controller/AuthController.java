package org.example.vehicleservicetracker.controller;

import jakarta.validation.Valid;
import org.example.vehicleservicetracker.dto.ChangePasswordRequest;
import org.example.vehicleservicetracker.dto.LoginRequest;
import org.example.vehicleservicetracker.dto.LoginResponse;
import org.example.vehicleservicetracker.dto.UserProfile;
import org.example.vehicleservicetracker.service.AuthService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/login")
    public LoginResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @GetMapping("/me")
    public UserProfile me(Authentication authentication) {
        return authService.me(authentication.getName());
    }

    @PostMapping("/change-password")
    public ResponseEntity<Void> changePassword(Authentication authentication,
                                               @Valid @RequestBody ChangePasswordRequest request) {
        authService.changePassword(authentication.getName(), request);
        return ResponseEntity.noContent().build();
    }
}
