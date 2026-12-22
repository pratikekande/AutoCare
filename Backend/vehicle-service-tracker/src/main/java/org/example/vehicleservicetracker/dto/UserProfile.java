package org.example.vehicleservicetracker.dto;

import org.example.vehicleservicetracker.entity.Role;
import org.example.vehicleservicetracker.entity.User;

public record UserProfile(String username, String name, Role role, boolean mustChangePassword) {

    public static UserProfile from(User user) {
        return new UserProfile(user.getUsername(), user.getName(), user.getRole(), user.isMustChangePassword());
    }
}
