package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.entity.Notification;
import com.aahar.hotelpartner.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class NotificationController {

    private final NotificationService notificationService;

    @GetMapping("/hotel/{hotelId}")
    public ResponseEntity<List<Notification>> getNotificationsByHotelId(@PathVariable String hotelId) {
        return ResponseEntity.ok(notificationService.getNotificationsByHotelId(hotelId));
    }

    @GetMapping("/hotel/{hotelId}/unread")
    public ResponseEntity<List<Notification>> getUnreadNotificationsByHotelId(@PathVariable String hotelId) {
        return ResponseEntity.ok(notificationService.getUnreadNotificationsByHotelId(hotelId));
    }

    @GetMapping("/hotel/{hotelId}/unread/count")
    public ResponseEntity<Long> countUnreadNotificationsByHotelId(@PathVariable String hotelId) {
        return ResponseEntity.ok(notificationService.countUnreadNotificationsByHotelId(hotelId));
    }

    @PostMapping
    public ResponseEntity<Notification> createNotification(@RequestBody Notification notification) {
        return ResponseEntity.ok(notificationService.createNotification(notification));
    }

    @GetMapping("/{id}")
    public ResponseEntity<Notification> getNotificationById(@PathVariable String id) {
        Optional<Notification> notification = notificationService.getNotificationById(id);
        return notification.map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/read")
    public ResponseEntity<Notification> markAsRead(@PathVariable String id) {
        return ResponseEntity.ok(notificationService.markAsRead(id));
    }

    @PutMapping("/hotel/{hotelId}/read-all")
    public ResponseEntity<Void> markAllAsRead(@PathVariable String hotelId) {
        notificationService.markAllAsRead(hotelId);
        return ResponseEntity.noContent().build();
    }
}
