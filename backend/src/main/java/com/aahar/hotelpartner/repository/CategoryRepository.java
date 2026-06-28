package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Category;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CategoryRepository extends JpaRepository<Category, String> {
    List<Category> findByHotelIdOrderByDisplayOrder(String hotelId);
}
