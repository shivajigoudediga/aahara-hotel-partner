package com.aahar.hotelpartner.dto;

import lombok.Builder;
import lombok.Data;

import java.util.List;

@Data
@Builder
public class PublicMenuItemResponse {
    private String id;
    private String restaurantId;
    private String hotelId;
    private String categoryId;
    private String name;
    private String description;
    private Double price;
    private List<String> imageUrls;
    private String imageUrl;
    private Boolean isAvailable;
    private Boolean isVeg;
    private Integer preparationTime;
    private List<String> variants;
    private List<String> addOns;
    private Integer stockQuantity;
}
