package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Order;
import com.aahar.hotelpartner.entity.OrderStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface OrderRepository extends JpaRepository<Order, String> {
    List<Order> findByHotelId(String hotelId);
    List<Order> findByCustomerIdOrderByCreatedAtDesc(String customerId);
    List<Order> findByHotelIdAndStatus(String hotelId, OrderStatus status);
    List<Order> findByHotelIdAndCreatedAtBetween(String hotelId, LocalDateTime start, LocalDateTime end);
}
