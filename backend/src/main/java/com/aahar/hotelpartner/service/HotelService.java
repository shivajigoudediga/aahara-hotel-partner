package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Hotel;
import com.aahar.hotelpartner.repository.HotelRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class HotelService {

    private final HotelRepository hotelRepository;

    public Optional<Hotel> getHotelById(String id) {
        return hotelRepository.findById(id);
    }

    public Hotel updateHotel(String id, Hotel hotelDetails) {
        Hotel hotel = hotelRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Hotel not found"));
        hotel.setName(hotelDetails.getName());
        hotel.setOwnerName(hotelDetails.getOwnerName());
        hotel.setPhoneNumber(hotelDetails.getPhoneNumber());
        hotel.setEmail(hotelDetails.getEmail());
        hotel.setAddress(hotelDetails.getAddress());
        hotel.setGstNumber(hotelDetails.getGstNumber());
        hotel.setFssaiLicenseNumber(hotelDetails.getFssaiLicenseNumber());
        hotel.setLogoUrl(hotelDetails.getLogoUrl());
        hotel.setBannerUrl(hotelDetails.getBannerUrl());
        hotel.setDescription(hotelDetails.getDescription());
        hotel.setOpeningHours(hotelDetails.getOpeningHours());
        hotel.setClosingHours(hotelDetails.getClosingHours());
        hotel.setDeliveryRadius(hotelDetails.getDeliveryRadius());
        return hotelRepository.save(hotel);
    }
}
