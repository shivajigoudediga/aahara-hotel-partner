package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.dto.DeliveryLocationRequest;
import com.aahar.hotelpartner.dto.DeliveryLocationResponse;
import com.aahar.hotelpartner.entity.DeliveryLocation;
import com.aahar.hotelpartner.repository.DeliveryLocationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class DeliveryTrackingService {

    private final DeliveryLocationRepository deliveryLocationRepository;

    public DeliveryLocationResponse updateLocation(String orderId, DeliveryLocationRequest request) {
        DeliveryLocation location = deliveryLocationRepository.findById(orderId)
                .orElseGet(() -> {
                    DeliveryLocation newLocation = new DeliveryLocation();
                    newLocation.setOrderId(orderId);
                    return newLocation;
                });

        location.setLatitude(request.getLatitude());
        location.setLongitude(request.getLongitude());
        location.setAccuracyMeters(request.getAccuracyMeters());
        location.setHeading(request.getHeading());
        location.setSpeedMetersPerSecond(request.getSpeedMetersPerSecond());
        location.setDeliveryPartnerName(request.getDeliveryPartnerName());
        location.setDeliveryPartnerPhone(request.getDeliveryPartnerPhone());

        return toResponse(deliveryLocationRepository.save(location));
    }

    public DeliveryLocationResponse getLocation(String orderId) {
        return deliveryLocationRepository.findById(orderId)
                .map(this::toResponse)
                .orElseThrow(() -> new RuntimeException("Delivery location not found"));
    }

    private DeliveryLocationResponse toResponse(DeliveryLocation location) {
        return DeliveryLocationResponse.builder()
                .orderId(location.getOrderId())
                .latitude(location.getLatitude())
                .longitude(location.getLongitude())
                .accuracyMeters(location.getAccuracyMeters())
                .heading(location.getHeading())
                .speedMetersPerSecond(location.getSpeedMetersPerSecond())
                .deliveryPartnerName(location.getDeliveryPartnerName())
                .deliveryPartnerPhone(location.getDeliveryPartnerPhone())
                .updatedAt(location.getUpdatedAt())
                .build();
    }
}
