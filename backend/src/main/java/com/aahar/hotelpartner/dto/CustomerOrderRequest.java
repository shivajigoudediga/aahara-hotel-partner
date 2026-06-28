package com.aahar.hotelpartner.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

@Data
public class CustomerOrderRequest {

    @NotBlank
    private String hotelId;

    private String customerId;

    @NotBlank
    private String customerName;

    @NotBlank
    private String customerPhone;

    @NotBlank
    private String deliveryAddress;

    @NotNull
    private Double totalAmount;

    private String paymentMethod;

    private String paymentId;

    @Valid
    @NotEmpty
    private List<CustomerOrderItemRequest> items;
}
