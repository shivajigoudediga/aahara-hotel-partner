package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.entity.MenuItem;
import com.aahar.hotelpartner.service.MenuItemService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/menu-items")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class MenuItemController {

    private final MenuItemService menuItemService;

    @GetMapping("/hotel/{hotelId}")
    public ResponseEntity<List<MenuItem>> getMenuItemsByHotelId(@PathVariable String hotelId) {
        return ResponseEntity.ok(menuItemService.getMenuItemsByHotelId(hotelId));
    }

    @GetMapping("/hotel/{hotelId}/search")
    public ResponseEntity<Page<MenuItem>> searchMenuItems(
            @PathVariable String hotelId,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) Boolean isVeg,
            @RequestParam(required = false) Boolean isAvailable,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(menuItemService.searchMenuItems(
                hotelId,
                query,
                isVeg,
                isAvailable,
                PageRequest.of(page, size)
        ));
    }

    @GetMapping("/hotel/{hotelId}/category/{categoryId}")
    public ResponseEntity<List<MenuItem>> getMenuItemsByHotelIdAndCategoryId(
            @PathVariable String hotelId,
            @PathVariable String categoryId) {
        return ResponseEntity.ok(menuItemService.getMenuItemsByHotelIdAndCategoryId(hotelId, categoryId));
    }

    @PostMapping
    public ResponseEntity<MenuItem> createMenuItem(@RequestBody MenuItem menuItem) {
        return ResponseEntity.ok(menuItemService.createMenuItem(menuItem));
    }

    @GetMapping("/{id}")
    public ResponseEntity<MenuItem> getMenuItemById(@PathVariable String id) {
        return menuItemService.getMenuItemById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    public ResponseEntity<MenuItem> updateMenuItem(@PathVariable String id, @RequestBody MenuItem menuItemDetails) {
        return ResponseEntity.ok(menuItemService.updateMenuItem(id, menuItemDetails));
    }

    @PatchMapping("/{id}/availability")
    public ResponseEntity<MenuItem> updateAvailability(
            @PathVariable String id,
            @RequestParam Boolean isAvailable) {
        return ResponseEntity.ok(menuItemService.updateAvailability(id, isAvailable));
    }

    @PatchMapping("/{id}/stock")
    public ResponseEntity<MenuItem> updateStock(
            @PathVariable String id,
            @RequestParam Integer stockQuantity) {
        return ResponseEntity.ok(menuItemService.updateStock(id, stockQuantity));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteMenuItem(@PathVariable String id) {
        menuItemService.deleteMenuItem(id);
        return ResponseEntity.noContent().build();
    }
}
