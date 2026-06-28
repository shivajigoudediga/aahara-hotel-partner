package com.aahar.hotelpartner.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "delivery_locations")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class DeliveryLocation {

    @Id
    private String orderId;

    @Column(nullable = false)
    private Double latitude;

    @Column(nullable = false)
    private Double longitude;

    private Double accuracyMeters;

    private Double heading;

    private Double speedMetersPerSecond;

    private String deliveryPartnerName;

    private String deliveryPartnerPhone;

    @UpdateTimestamp
    private LocalDateTime updatedAt;
}
