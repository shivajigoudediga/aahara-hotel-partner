package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.dto.CustomerOrderItemResponse;
import com.aahar.hotelpartner.dto.CustomerOrderRequest;
import com.aahar.hotelpartner.dto.CustomerOrderResponse;
import com.aahar.hotelpartner.entity.Order;
import com.aahar.hotelpartner.entity.OrderItem;
import com.aahar.hotelpartner.entity.OrderStatus;
import com.aahar.hotelpartner.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final RealtimeNotificationService realtimeNotificationService;

    @Transactional
    public CustomerOrderResponse createCustomerOrder(CustomerOrderRequest request) {
        Order order = new Order();
        order.setHotelId(request.getHotelId());
        order.setCustomerId(
                request.getCustomerId() == null || request.getCustomerId().isBlank()
                        ? "guest"
                        : request.getCustomerId()
        );
        order.setCustomerName(request.getCustomerName());
        order.setCustomerPhone(request.getCustomerPhone());
        order.setDeliveryAddress(request.getDeliveryAddress());
        order.setTotalAmount(request.getTotalAmount());
        order.setPaymentMethod(request.getPaymentMethod());
        order.setPaymentId(request.getPaymentId());
        order.setStatus(OrderStatus.NEW_ORDER);
        order.setItems(new ArrayList<>());

        request.getItems().forEach(itemRequest -> {
            OrderItem item = new OrderItem();
            item.setOrder(order);
            item.setMenuItemId(itemRequest.getMenuItemId());
            item.setName(itemRequest.getName());
            item.setPrice(itemRequest.getPrice());
            item.setQuantity(itemRequest.getQuantity());
            order.getItems().add(item);
        });

        Order savedOrder = orderRepository.save(order);
        realtimeNotificationService.publishHotelEvent(savedOrder.getHotelId(), "ORDERS", savedOrder);
        realtimeNotificationService.publishHotelEvent(savedOrder.getHotelId(), "DASHBOARD", savedOrder);
        return toCustomerOrderResponse(savedOrder);
    }

    public List<Order> getOrdersByHotelId(String hotelId) {
        return orderRepository.findByHotelId(hotelId);
    }

    public List<Order> getOrdersByCustomerId(String customerId) {
        return orderRepository.findByCustomerIdOrderByCreatedAtDesc(customerId);
    }

    public List<Order> getOrdersByHotelIdAndStatus(String hotelId, OrderStatus status) {
        return orderRepository.findByHotelIdAndStatus(hotelId, status);
    }

    public Order updateOrderStatus(String orderId, OrderStatus status) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));
        order.setStatus(status);
        Order savedOrder = orderRepository.save(order);
        realtimeNotificationService.publishHotelEvent(savedOrder.getHotelId(), "ORDERS", savedOrder);
        realtimeNotificationService.publishHotelEvent(savedOrder.getHotelId(), "DASHBOARD", savedOrder);
        return savedOrder;
    }

    public List<Order> getTodayOrders(String hotelId) {
        LocalDateTime startOfDay = LocalDate.now().atStartOfDay();
        LocalDateTime endOfDay = LocalDate.now().atTime(LocalTime.MAX);
        return orderRepository.findByHotelIdAndCreatedAtBetween(hotelId, startOfDay, endOfDay);
    }

    private CustomerOrderResponse toCustomerOrderResponse(Order order) {
        return CustomerOrderResponse.builder()
                .id(order.getId())
                .hotelId(order.getHotelId())
                .customerId(order.getCustomerId())
                .customerName(order.getCustomerName())
                .customerPhone(order.getCustomerPhone())
                .deliveryAddress(order.getDeliveryAddress())
                .totalAmount(order.getTotalAmount())
                .status(order.getStatus())
                .paymentMethod(order.getPaymentMethod())
                .paymentId(order.getPaymentId())
                .createdAt(order.getCreatedAt())
                .items(order.getItems().stream()
                        .map(item -> CustomerOrderItemResponse.builder()
                                .id(item.getId())
                                .menuItemId(item.getMenuItemId())
                                .name(item.getName())
                                .price(item.getPrice())
                                .quantity(item.getQuantity())
                                .build())
                        .toList())
                .build();
    }
}
