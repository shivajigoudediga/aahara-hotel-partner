package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.service.AnalyticsService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/analytics")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class AnalyticsController {

    private final AnalyticsService analyticsService;

    @GetMapping("/dashboard/{hotelId}")
    public ResponseEntity<Map<String, Object>> getDashboardStats(@PathVariable String hotelId) {
        return ResponseEntity.ok(analyticsService.getDashboardStats(hotelId));
    }

    @GetMapping("/daily-revenue/{hotelId}")
    public ResponseEntity<Map<String, Object>> getDailyRevenue(@PathVariable String hotelId, @RequestParam(defaultValue = "7") int days) {
        return ResponseEntity.ok(analyticsService.getDailyRevenue(hotelId, days));
    }
}
