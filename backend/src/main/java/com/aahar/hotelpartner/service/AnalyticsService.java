package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Order;
import com.aahar.hotelpartner.entity.OrderStatus;
import com.aahar.hotelpartner.repository.MenuItemRepository;
import com.aahar.hotelpartner.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AnalyticsService {

    private final OrderRepository orderRepository;
    private final MenuItemRepository menuItemRepository;

    public Map<String, Object> getDashboardStats(String hotelId) {
        Map<String, Object> stats = new HashMap<>();

        LocalDateTime startOfDay = LocalDate.now().atStartOfDay();
        LocalDateTime endOfDay = LocalDate.now().atTime(LocalTime.MAX);

        List<Order> todayOrders = orderRepository.findByHotelIdAndCreatedAtBetween(hotelId, startOfDay, endOfDay);
        double todayRevenue = todayOrders.stream()
                .filter(o -> o.getStatus() == OrderStatus.DELIVERED)
                .mapToDouble(Order::getTotalAmount)
                .sum();

        List<Order> allOrders = orderRepository.findByHotelId(hotelId);
        long totalOrders = allOrders.size();
        long pendingOrders = allOrders.stream().filter(o -> o.getStatus() == OrderStatus.NEW_ORDER).count();
        long completedOrders = allOrders.stream().filter(o -> o.getStatus() == OrderStatus.DELIVERED).count();
        long totalMenuItems = menuItemRepository.findByHotelId(hotelId).size();

        stats.put("todayRevenue", todayRevenue);
        stats.put("totalOrders", totalOrders);
        stats.put("pendingOrders", pendingOrders);
        stats.put("completedOrders", completedOrders);
        stats.put("totalMenuItems", totalMenuItems);

        return stats;
    }

    public Map<String, Object> getDailyRevenue(String hotelId, int days) {
        Map<String, Object> data = new HashMap<>();
        LocalDate today = LocalDate.now();

        for (int i = days - 1; i >= 0; i--) {
            LocalDate date = today.minusDays(i);
            LocalDateTime start = date.atStartOfDay();
            LocalDateTime end = date.atTime(LocalTime.MAX);

            List<Order> orders = orderRepository.findByHotelIdAndCreatedAtBetween(hotelId, start, end);
            double revenue = orders.stream()
                    .filter(o -> o.getStatus() == OrderStatus.DELIVERED)
                    .mapToDouble(Order::getTotalAmount)
                    .sum();

            data.put(date.toString(), revenue);
        }

        return data;
    }
}
