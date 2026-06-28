package com.aahar.hotelpartner.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class RegisterHotelRequest {
    private String name;
    private String ownerName;
    private String phoneNumber;
    private String email;
    private String password;
    private String address;
    private String gstNumber;
    private String fssaiLicenseNumber;
}
