package com.aahar.hotelpartner.dto;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class PublicRestaurantResponse {
    private String id;
    private String name;
    private String address;
    private String phone;
    private Double rating;
    private String deliveryTime;
    private Double distance;
    private String cuisine;
    private Boolean isActive;
    private String imageUrl;
    private String logoUrl;
    private String bannerUrl;
    private String description;
    private String city;
    private String state;
    private Double latitude;
    private Double longitude;
}
