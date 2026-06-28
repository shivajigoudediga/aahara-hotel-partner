package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Hotel;
import com.aahar.hotelpartner.repository.HotelRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class ProfileService {

    private final HotelRepository hotelRepository;
    private final PasswordEncoder passwordEncoder;

    public Optional<Hotel> getProfile(String hotelId) {
        return hotelRepository.findById(hotelId);
    }

    public Hotel updateProfile(String hotelId, Hotel hotelDetails) {
        Hotel hotel = hotelRepository.findById(hotelId)
                .orElseThrow(() -> new RuntimeException("Hotel not found"));
        hotel.setName(hotelDetails.getName());
        hotel.setOwnerName(hotelDetails.getOwnerName());
        hotel.setPhoneNumber(hotelDetails.getPhoneNumber());
        hotel.setEmail(hotelDetails.getEmail());
        hotel.setAddress(hotelDetails.getAddress());
        hotel.setState(hotelDetails.getState());
        hotel.setDistrict(hotelDetails.getDistrict());
        hotel.setCity(hotelDetails.getCity());
        hotel.setPincode(hotelDetails.getPincode());
        hotel.setGstNumber(hotelDetails.getGstNumber());
        hotel.setFssaiLicenseNumber(hotelDetails.getFssaiLicenseNumber());
        hotel.setHotelType(hotelDetails.getHotelType());
        hotel.setLogoUrl(hotelDetails.getLogoUrl());
        hotel.setBannerUrl(hotelDetails.getBannerUrl());
        hotel.setShopImages(hotelDetails.getShopImages());
        hotel.setLatitude(hotelDetails.getLatitude());
        hotel.setLongitude(hotelDetails.getLongitude());
        hotel.setDescription(hotelDetails.getDescription());
        hotel.setOpeningHours(hotelDetails.getOpeningHours());
        hotel.setClosingHours(hotelDetails.getClosingHours());
        hotel.setDeliveryRadius(hotelDetails.getDeliveryRadius());
        return hotelRepository.save(hotel);
    }

    public Hotel changePassword(String hotelId, String oldPassword, String newPassword) {
        Hotel hotel = hotelRepository.findById(hotelId)
                .orElseThrow(() -> new RuntimeException("Hotel not found"));
        
        if (!passwordEncoder.matches(oldPassword, hotel.getPassword())) {
            throw new RuntimeException("Invalid old password");
        }
        
        hotel.setPassword(passwordEncoder.encode(newPassword));
        return hotelRepository.save(hotel);
    }
}
