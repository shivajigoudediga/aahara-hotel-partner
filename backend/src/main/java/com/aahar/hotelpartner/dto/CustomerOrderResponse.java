package com.aahar.hotelpartner.dto;

import com.aahar.hotelpartner.entity.OrderStatus;
import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
public class CustomerOrderResponse {
    private String id;
    private String hotelId;
    private String customerId;
    private String customerName;
    private String customerPhone;
    private String deliveryAddress;
    private Double totalAmount;
    private OrderStatus status;
    private String paymentMethod;
    private String paymentId;
    private LocalDateTime createdAt;
    private List<CustomerOrderItemResponse> items;
}
