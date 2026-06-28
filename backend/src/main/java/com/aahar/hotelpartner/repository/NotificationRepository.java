package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Notification;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface NotificationRepository extends JpaRepository<Notification, String> {
    List<Notification> findByHotelIdOrderByCreatedAtDesc(String hotelId);
    List<Notification> findByHotelIdAndIsReadFalse(String hotelId);
    long countByHotelIdAndIsReadFalse(String hotelId);
}
