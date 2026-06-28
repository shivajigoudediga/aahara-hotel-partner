package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.dto.ApiResponse;
import com.aahar.hotelpartner.dto.CustomerOrderRequest;
import com.aahar.hotelpartner.dto.CustomerOrderResponse;
import com.aahar.hotelpartner.entity.Order;
import com.aahar.hotelpartner.entity.OrderStatus;
import com.aahar.hotelpartner.service.OrderService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class OrderController {

    private final OrderService orderService;

    @PostMapping("/customer")
    public ResponseEntity<ApiResponse<CustomerOrderResponse>> createCustomerOrder(
            @Valid @RequestBody CustomerOrderRequest request
    ) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Order placed successfully",
                orderService.createCustomerOrder(request)
        ));
    }

    @GetMapping("/customer/{customerId}")
    public ResponseEntity<ApiResponse<List<Order>>> getOrdersByCustomerId(@PathVariable String customerId) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Customer orders fetched successfully",
                orderService.getOrdersByCustomerId(customerId)
        ));
    }

    @GetMapping("/hotel/{hotelId}")
    public ResponseEntity<List<Order>> getOrdersByHotelId(@PathVariable String hotelId) {
        return ResponseEntity.ok(orderService.getOrdersByHotelId(hotelId));
    }

    @GetMapping("/hotel/{hotelId}/status/{status}")
    public ResponseEntity<List<Order>> getOrdersByHotelIdAndStatus(
            @PathVariable String hotelId,
            @PathVariable OrderStatus status) {
        return ResponseEntity.ok(orderService.getOrdersByHotelIdAndStatus(hotelId, status));
    }

    @GetMapping("/hotel/{hotelId}/today")
    public ResponseEntity<List<Order>> getTodayOrders(@PathVariable String hotelId) {
        return ResponseEntity.ok(orderService.getTodayOrders(hotelId));
    }

    @PutMapping("/{orderId}/status")
    public ResponseEntity<Order> updateOrderStatus(
            @PathVariable String orderId,
            @RequestParam OrderStatus status) {
        return ResponseEntity.ok(orderService.updateOrderStatus(orderId, status));
    }
}
