package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.entity.Hotel;
import com.aahar.hotelpartner.service.ProfileService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/profile")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class ProfileController {

    private final ProfileService profileService;

    @GetMapping("/{hotelId}")
    public ResponseEntity<Hotel> getProfile(@PathVariable String hotelId) {
        Optional<Hotel> hotel = profileService.getProfile(hotelId);
        return hotel.map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{hotelId}")
    public ResponseEntity<Hotel> updateProfile(@PathVariable String hotelId, @RequestBody Hotel hotelDetails) {
        return ResponseEntity.ok(profileService.updateProfile(hotelId, hotelDetails));
    }

    @PostMapping("/{hotelId}/change-password")
    public ResponseEntity<Hotel> changePassword(@PathVariable String hotelId, @RequestBody Map<String, String> passwordData) {
        String oldPassword = passwordData.get("oldPassword");
        String newPassword = passwordData.get("newPassword");
        return ResponseEntity.ok(profileService.changePassword(hotelId, oldPassword, newPassword));
    }
}
