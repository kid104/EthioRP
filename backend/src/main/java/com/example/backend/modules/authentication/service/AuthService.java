package com.example.backend.modules.authentication.service;

import com.example.backend.modules.users.entity.Role;
import com.example.backend.modules.users.entity.User;
import com.example.backend.modules.users.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;
import java.util.Optional;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthService(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public Map<String, Object> register(Map<String, String> body) {
        String fullName = body.getOrDefault("fullName", "").trim();
        String businessName = body.getOrDefault("businessName", "").trim();
        String email = body.getOrDefault("email", "").trim().toLowerCase();
        String password = body.getOrDefault("password", "");
        String roleStr = body.getOrDefault("role", "OWNER").toUpperCase();

        if (fullName.isEmpty() || businessName.isEmpty() || email.isEmpty() || password.length() < 6) {
            throw new IllegalArgumentException(
                    "All fields are required and password must be at least 6 characters.");
        }

        if (userRepository.existsByEmail(email)) {
            throw new IllegalStateException("An account with this email already exists.");
        }

        Role role;
        try {
            role = Role.valueOf(roleStr);
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Invalid role. Use OWNER, MANAGER, or STAFF.");
        }

        User user = new User(
                fullName,
                businessName,
                email,
                passwordEncoder.encode(password),
                role);

        User saved = userRepository.save(user);

        return Map.of(
                "id", saved.getId(),
                "fullName", saved.getFullName(),
                "businessName", saved.getBusinessName(),
                "email", saved.getEmail(),
                "role", saved.getRole().name(),
                "message", "Account created successfully.");
    }

    @Transactional(readOnly = true)
    public Optional<Map<String, Object>> login(Map<String, String> body) {
        String email = body.getOrDefault("email", "").trim().toLowerCase();
        String password = body.getOrDefault("password", "");

        Optional<User> optionalUser = userRepository.findByEmail(email);
        if (optionalUser.isEmpty() || !passwordEncoder.matches(password, optionalUser.get().getPassword())) {
            return Optional.empty();
        }

        User user = optionalUser.get();
        return Optional.of(Map.of(
                "id", user.getId(),
                "fullName", user.getFullName(),
                "businessName", user.getBusinessName(),
                "email", user.getEmail(),
                "role", user.getRole().name(),
                "message", "Login successful."));
    }

    @Transactional
    public Map<String, Object> updateProfile(Long id, Map<String, String> body) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("User not found."));

        String fullName = body.getOrDefault("fullName", user.getFullName()).trim();
        String businessName = body.getOrDefault("businessName", user.getBusinessName()).trim();
        String email = body.getOrDefault("email", user.getEmail()).trim().toLowerCase();
        String roleStr = body.getOrDefault("role", user.getRole().name()).trim().toUpperCase();
        String currentPassword = body.getOrDefault("currentPassword", "");
        String newPassword = body.getOrDefault("newPassword", "");

        if (fullName.isEmpty() || businessName.isEmpty() || email.isEmpty()) {
            throw new IllegalArgumentException("Full name, business name, and email are required.");
        }

        if (!email.equals(user.getEmail()) && userRepository.existsByEmail(email)) {
            throw new IllegalStateException("An account with this email already exists.");
        }

        Role role;
        try {
            role = Role.valueOf(roleStr);
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Invalid role. Use OWNER, MANAGER, or STAFF.");
        }

        if (!newPassword.isEmpty()) {
            if (newPassword.length() < 6) {
                throw new IllegalArgumentException("New password must be at least 6 characters.");
            }
            if (currentPassword.isEmpty() || !passwordEncoder.matches(currentPassword, user.getPassword())) {
                throw new IllegalArgumentException("Current password is incorrect.");
            }
            user.setPassword(passwordEncoder.encode(newPassword));
        }

        user.setFullName(fullName);
        user.setBusinessName(businessName);
        user.setEmail(email);
        user.setRole(role);

        User saved = userRepository.save(user);

        return Map.of(
                "id", saved.getId(),
                "fullName", saved.getFullName(),
                "businessName", saved.getBusinessName(),
                "email", saved.getEmail(),
                "role", saved.getRole().name(),
                "message", "Profile updated successfully.");
    }
}
