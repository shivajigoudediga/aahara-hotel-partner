package com.aahar.hotelpartner.dto;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class CustomerOrderItemResponse {
    private String id;
    private String menuItemId;
    private String name;
    private Double price;
    private Integer quantity;
}
