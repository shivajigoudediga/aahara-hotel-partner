package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Coupon;
import com.aahar.hotelpartner.repository.CouponRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class CouponService {

    private final CouponRepository couponRepository;

    public List<Coupon> getCouponsByHotelId(String hotelId) {
        return couponRepository.findByHotelIdOrderByCreatedAtDesc(hotelId);
    }

    public Coupon createCoupon(Coupon coupon) {
        return couponRepository.save(coupon);
    }

    public Optional<Coupon> getCouponById(String id) {
        return couponRepository.findById(id);
    }

    public Optional<Coupon> getCouponByCode(String code) {
        return couponRepository.findByCode(code);
    }

    public Coupon updateCoupon(String id, Coupon couponDetails) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Coupon not found"));
        coupon.setCode(couponDetails.getCode());
        coupon.setDiscountPercentage(couponDetails.getDiscountPercentage());
        coupon.setMaxDiscountAmount(couponDetails.getMaxDiscountAmount());
        coupon.setMinOrderAmount(couponDetails.getMinOrderAmount());
        coupon.setExpiryDate(couponDetails.getExpiryDate());
        coupon.setMaxUses(couponDetails.getMaxUses());
        coupon.setIsActive(couponDetails.getIsActive());
        return couponRepository.save(coupon);
    }

    public void deleteCoupon(String id) {
        couponRepository.deleteById(id);
    }
}
