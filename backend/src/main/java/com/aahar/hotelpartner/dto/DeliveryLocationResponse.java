package com.aahar.hotelpartner.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class DeliveryLocationResponse {
    private String orderId;
    private Double latitude;
    private Double longitude;
    private Double accuracyMeters;
    private Double heading;
    private Double speedMetersPerSecond;
    private String deliveryPartnerName;
    private String deliveryPartnerPhone;
    private LocalDateTime updatedAt;
}
