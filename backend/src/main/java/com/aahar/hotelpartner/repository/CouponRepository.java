package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Coupon;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CouponRepository extends JpaRepository<Coupon, String> {
    List<Coupon> findByHotelIdOrderByCreatedAtDesc(String hotelId);
    Optional<Coupon> findByCode(String code);
}
