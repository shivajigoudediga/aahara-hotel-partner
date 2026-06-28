package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Notification;
import com.aahar.hotelpartner.repository.NotificationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notificationRepository;

    public List<Notification> getNotificationsByHotelId(String hotelId) {
        return notificationRepository.findByHotelIdOrderByCreatedAtDesc(hotelId);
    }

    public List<Notification> getUnreadNotificationsByHotelId(String hotelId) {
        return notificationRepository.findByHotelIdAndIsReadFalse(hotelId);
    }

    public long countUnreadNotificationsByHotelId(String hotelId) {
        return notificationRepository.countByHotelIdAndIsReadFalse(hotelId);
    }

    public Notification createNotification(Notification notification) {
        return notificationRepository.save(notification);
    }

    public Optional<Notification> getNotificationById(String id) {
        return notificationRepository.findById(id);
    }

    public Notification markAsRead(String id) {
        Notification notification = notificationRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Notification not found"));
        notification.setIsRead(true);
        return notificationRepository.save(notification);
    }

    public void markAllAsRead(String hotelId) {
        List<Notification> notifications = notificationRepository.findByHotelIdAndIsReadFalse(hotelId);
        notifications.forEach(n -> n.setIsRead(true));
        notificationRepository.saveAll(notifications);
    }
}
