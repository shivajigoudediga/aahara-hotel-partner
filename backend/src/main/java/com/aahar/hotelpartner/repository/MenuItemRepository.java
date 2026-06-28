package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.MenuItem;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MenuItemRepository extends JpaRepository<MenuItem, String> {
    List<MenuItem> findByHotelId(String hotelId);
    Page<MenuItem> findByHotelId(String hotelId, Pageable pageable);
    List<MenuItem> findByHotelIdAndCategoryId(String hotelId, String categoryId);
    List<MenuItem> findByHotelIdAndIsAvailableTrue(String hotelId);
    List<MenuItem> findByHotelIdAndCategoryIdAndIsAvailableTrue(String hotelId, String categoryId);
}
