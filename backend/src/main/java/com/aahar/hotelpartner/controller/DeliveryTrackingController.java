package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.dto.ApiResponse;
import com.aahar.hotelpartner.dto.DeliveryLocationRequest;
import com.aahar.hotelpartner.dto.DeliveryLocationResponse;
import com.aahar.hotelpartner.service.DeliveryTrackingService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/delivery-tracking")
@RequiredArgsConstructor
public class DeliveryTrackingController {

    private final DeliveryTrackingService deliveryTrackingService;

    @PutMapping("/{orderId}/location")
    public ResponseEntity<ApiResponse<DeliveryLocationResponse>> updateLocation(
            @PathVariable String orderId,
            @Valid @RequestBody DeliveryLocationRequest request
    ) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Delivery location updated successfully",
                deliveryTrackingService.updateLocation(orderId, request)
        ));
    }

    @GetMapping("/{orderId}/location")
    public ResponseEntity<ApiResponse<DeliveryLocationResponse>> getLocation(@PathVariable String orderId) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Delivery location fetched successfully",
                deliveryTrackingService.getLocation(orderId)
        ));
    }
}
