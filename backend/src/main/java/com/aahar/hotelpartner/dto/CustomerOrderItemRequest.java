package com.aahar.hotelpartner.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CustomerOrderItemRequest {

    @NotBlank
    private String menuItemId;

    @NotBlank
    private String name;

    @NotNull
    @DecimalMin("0.0")
    private Double price;

    @NotNull
    @Min(1)
    private Integer quantity;
}
