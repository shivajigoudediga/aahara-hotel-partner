package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.MenuItem;
import com.aahar.hotelpartner.repository.MenuItemRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class MenuItemService {

    private final MenuItemRepository menuItemRepository;
    private final RealtimeNotificationService realtimeNotificationService;

    public List<MenuItem> getMenuItemsByHotelId(String hotelId) {
        return menuItemRepository.findByHotelId(hotelId);
    }

    public List<MenuItem> getMenuItemsByHotelIdAndCategoryId(String hotelId, String categoryId) {
        return menuItemRepository.findByHotelIdAndCategoryId(hotelId, categoryId);
    }

    public MenuItem createMenuItem(MenuItem menuItem) {
        MenuItem savedItem = menuItemRepository.save(menuItem);
        realtimeNotificationService.publishHotelEvent(savedItem.getHotelId(), "INVENTORY", savedItem);
        return savedItem;
    }

    public Optional<MenuItem> getMenuItemById(String id) {
        return menuItemRepository.findById(id);
    }

    public MenuItem updateMenuItem(String id, MenuItem menuItemDetails) {
        MenuItem menuItem = menuItemRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Menu item not found"));
        menuItem.setName(menuItemDetails.getName());
        menuItem.setDescription(menuItemDetails.getDescription());
        menuItem.setPrice(menuItemDetails.getPrice());
        menuItem.setImageUrls(menuItemDetails.getImageUrls());
        menuItem.setIsAvailable(menuItemDetails.getIsAvailable());
        menuItem.setIsVeg(menuItemDetails.getIsVeg());
        menuItem.setPreparationTime(menuItemDetails.getPreparationTime());
        menuItem.setCategoryId(menuItemDetails.getCategoryId());
        menuItem.setVariants(menuItemDetails.getVariants());
        menuItem.setAddOns(menuItemDetails.getAddOns());
        menuItem.setStockQuantity(menuItemDetails.getStockQuantity());
        MenuItem savedItem = menuItemRepository.save(menuItem);
        realtimeNotificationService.publishHotelEvent(savedItem.getHotelId(), "INVENTORY", savedItem);
        return savedItem;
    }

    public MenuItem updateAvailability(String id, Boolean isAvailable) {
        MenuItem menuItem = menuItemRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Menu item not found"));
        menuItem.setIsAvailable(isAvailable);
        MenuItem savedItem = menuItemRepository.save(menuItem);
        realtimeNotificationService.publishHotelEvent(savedItem.getHotelId(), "INVENTORY", savedItem);
        return savedItem;
    }

    public MenuItem updateStock(String id, Integer stockQuantity) {
        if (stockQuantity != null && stockQuantity < 0) {
            throw new IllegalArgumentException("Stock quantity cannot be negative");
        }
        MenuItem menuItem = menuItemRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Menu item not found"));
        menuItem.setStockQuantity(stockQuantity);
        if (stockQuantity != null && stockQuantity == 0) {
            menuItem.setIsAvailable(false);
        }
        MenuItem savedItem = menuItemRepository.save(menuItem);
        realtimeNotificationService.publishHotelEvent(savedItem.getHotelId(), "INVENTORY", savedItem);
        return savedItem;
    }

    public Page<MenuItem> searchMenuItems(
            String hotelId,
            String query,
            Boolean isVeg,
            Boolean isAvailable,
            Pageable pageable) {
        List<MenuItem> filteredItems = menuItemRepository.findByHotelId(hotelId).stream()
                .filter(item -> query == null || query.isBlank()
                        || item.getName().toLowerCase().contains(query.toLowerCase())
                        || (item.getDescription() != null
                        && item.getDescription().toLowerCase().contains(query.toLowerCase())))
                .filter(item -> isVeg == null || isVeg.equals(item.getIsVeg()))
                .filter(item -> isAvailable == null || isAvailable.equals(item.getIsAvailable()))
                .toList();

        int start = Math.min((int) pageable.getOffset(), filteredItems.size());
        int end = Math.min(start + pageable.getPageSize(), filteredItems.size());
        return new PageImpl<>(filteredItems.subList(start, end), pageable, filteredItems.size());
    }

    public void deleteMenuItem(String id) {
        menuItemRepository.deleteById(id);
    }
}
