package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Hotel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface HotelRepository extends JpaRepository<Hotel, String> {
    Optional<Hotel> findByEmail(String email);
    Optional<Hotel> findByPhoneNumber(String phoneNumber);
}
