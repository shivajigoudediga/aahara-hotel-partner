package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.dto.PublicMenuItemResponse;
import com.aahar.hotelpartner.dto.PublicRestaurantResponse;
import com.aahar.hotelpartner.entity.Hotel;
import com.aahar.hotelpartner.entity.MenuItem;
import com.aahar.hotelpartner.repository.HotelRepository;
import com.aahar.hotelpartner.repository.MenuItemRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class PublicRestaurantService {

    private static final double DEFAULT_RATING = 0.0;
    private static final double DEFAULT_DISTANCE = 0.0;

    private final HotelRepository hotelRepository;
    private final MenuItemRepository menuItemRepository;

    public List<PublicRestaurantResponse> getAllRestaurants() {
        return hotelRepository.findAll().stream()
                .map(this::toRestaurantResponse)
                .toList();
    }

    public PublicRestaurantResponse getRestaurantById(String id) {
        return hotelRepository.findById(id)
                .map(this::toRestaurantResponse)
                .orElseThrow(() -> new RuntimeException("Restaurant not found"));
    }

    public List<PublicRestaurantResponse> searchRestaurants(String query) {
        String normalizedQuery = query == null ? "" : query.toLowerCase(Locale.ROOT).trim();

        return hotelRepository.findAll().stream()
                .filter(hotel -> contains(hotel.getName(), normalizedQuery)
                        || contains(hotel.getCity(), normalizedQuery)
                        || contains(hotel.getState(), normalizedQuery)
                        || contains(hotel.getDescription(), normalizedQuery)
                        || contains(hotel.getHotelType() == null ? null : hotel.getHotelType().name(), normalizedQuery))
                .map(this::toRestaurantResponse)
                .toList();
    }

    public List<PublicMenuItemResponse> getMenuItemsByRestaurantId(String restaurantId) {
        return menuItemRepository.findByHotelIdAndIsAvailableTrue(restaurantId).stream()
                .map(this::toMenuItemResponse)
                .toList();
    }

    public List<PublicMenuItemResponse> getMenuItemsByRestaurantIdAndCategoryId(String restaurantId, String categoryId) {
        return menuItemRepository.findByHotelIdAndCategoryIdAndIsAvailableTrue(restaurantId, categoryId).stream()
                .map(this::toMenuItemResponse)
                .toList();
    }

    private PublicRestaurantResponse toRestaurantResponse(Hotel hotel) {
        return PublicRestaurantResponse.builder()
                .id(hotel.getId())
                .name(hotel.getName())
                .address(hotel.getAddress())
                .phone(hotel.getPhoneNumber())
                .rating(DEFAULT_RATING)
                .deliveryTime(formatDeliveryTime(hotel))
                .distance(DEFAULT_DISTANCE)
                .cuisine(hotel.getHotelType() == null ? "Restaurant" : hotel.getHotelType().name())
                .isActive(true)
                .imageUrl(firstAvailable(hotel.getBannerUrl(), hotel.getLogoUrl()))
                .logoUrl(hotel.getLogoUrl())
                .bannerUrl(hotel.getBannerUrl())
                .description(hotel.getDescription())
                .city(hotel.getCity())
                .state(hotel.getState())
                .latitude(hotel.getLatitude())
                .longitude(hotel.getLongitude())
                .build();
    }

    private PublicMenuItemResponse toMenuItemResponse(MenuItem menuItem) {
        String firstImageUrl = menuItem.getImageUrls() == null || menuItem.getImageUrls().isEmpty()
                ? null
                : menuItem.getImageUrls().get(0);

        return PublicMenuItemResponse.builder()
                .id(menuItem.getId())
                .restaurantId(menuItem.getHotelId())
                .hotelId(menuItem.getHotelId())
                .categoryId(menuItem.getCategoryId())
                .name(menuItem.getName())
                .description(menuItem.getDescription())
                .price(menuItem.getPrice())
                .imageUrls(menuItem.getImageUrls())
                .imageUrl(firstImageUrl)
                .isAvailable(menuItem.getIsAvailable())
                .isVeg(menuItem.getIsVeg())
                .preparationTime(menuItem.getPreparationTime())
                .variants(menuItem.getVariants())
                .addOns(menuItem.getAddOns())
                .stockQuantity(menuItem.getStockQuantity())
                .build();
    }

    private boolean contains(String value, String query) {
        return value != null && value.toLowerCase(Locale.ROOT).contains(query);
    }

    private String formatDeliveryTime(Hotel hotel) {
        if (hotel.getOpeningHours() != null && hotel.getClosingHours() != null) {
            return hotel.getOpeningHours() + " - " + hotel.getClosingHours();
        }
        return "30-40 mins";
    }

    private String firstAvailable(String primary, String secondary) {
        return primary != null && !primary.isBlank() ? primary : secondary;
    }
}
