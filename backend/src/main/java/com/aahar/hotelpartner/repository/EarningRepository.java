package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Earning;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface EarningRepository extends JpaRepository<Earning, String> {
    List<Earning> findByHotelIdOrderByCreatedAtDesc(String hotelId);
    List<Earning> findByHotelIdAndCreatedAtBetween(String hotelId, LocalDateTime start, LocalDateTime end);
}
