package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.dto.ApiResponse;
import com.aahar.hotelpartner.dto.PublicMenuItemResponse;
import com.aahar.hotelpartner.dto.PublicRestaurantResponse;
import com.aahar.hotelpartner.service.PublicRestaurantService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/restaurants")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class PublicRestaurantController {

    private final PublicRestaurantService publicRestaurantService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<PublicRestaurantResponse>>> getAllRestaurants() {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Restaurants fetched successfully",
                publicRestaurantService.getAllRestaurants()
        ));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<PublicRestaurantResponse>> getRestaurantById(@PathVariable String id) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Restaurant fetched successfully",
                publicRestaurantService.getRestaurantById(id)
        ));
    }

    @GetMapping("/search")
    public ResponseEntity<ApiResponse<List<PublicRestaurantResponse>>> searchRestaurants(@RequestParam String cuisine) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Restaurants searched successfully",
                publicRestaurantService.searchRestaurants(cuisine)
        ));
    }

    @GetMapping("/{id}/menu-items")
    public ResponseEntity<ApiResponse<List<PublicMenuItemResponse>>> getMenuItemsByRestaurantId(@PathVariable String id) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Menu items fetched successfully",
                publicRestaurantService.getMenuItemsByRestaurantId(id)
        ));
    }

    @GetMapping("/{id}/categories/{categoryId}/menu-items")
    public ResponseEntity<ApiResponse<List<PublicMenuItemResponse>>> getMenuItemsByRestaurantIdAndCategoryId(
            @PathVariable String id,
            @PathVariable String categoryId) {
        return ResponseEntity.ok(new ApiResponse<>(
                true,
                "Menu items fetched successfully",
                publicRestaurantService.getMenuItemsByRestaurantIdAndCategoryId(id, categoryId)
        ));
    }
}
