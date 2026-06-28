package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Review;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ReviewRepository extends JpaRepository<Review, String> {
    List<Review> findByHotelIdOrderByCreatedAtDesc(String hotelId);
    
    @Query("SELECT AVG(r.rating) FROM Review r WHERE r.hotelId = :hotelId")
    Optional<Double> averageRatingByHotelId(String hotelId);
}
