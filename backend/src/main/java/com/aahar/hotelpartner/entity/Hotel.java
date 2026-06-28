package com.aahar.hotelpartner.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "hotels")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Hotel {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String ownerName;

    @Column(nullable = false, unique = true)
    private String phoneNumber;

    @Column(nullable = false, unique = true)
    private String email;

    @Column(nullable = false)
    private String address;

    private String state;

    private String district;

    private String city;

    private String pincode;

    @Column(nullable = false, unique = true)
    private String gstNumber;

    @Column(nullable = false, unique = true)
    private String fssaiLicenseNumber;

    @Enumerated(EnumType.STRING)
    private HotelType hotelType;

    private String logoUrl;

    private String bannerUrl;

    @ElementCollection
    @CollectionTable(name = "hotel_images", joinColumns = @JoinColumn(name = "hotel_id"))
    @Column(name = "image_url")
    private java.util.List<String> shopImages;

    private Double latitude;

    private Double longitude;

    private String description;

    private String openingHours;

    private String closingHours;

    private Double deliveryRadius;

    @Column(nullable = false)
    private String password;
}
