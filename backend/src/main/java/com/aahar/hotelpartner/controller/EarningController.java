package com.aahar.hotelpartner.controller;

import com.aahar.hotelpartner.entity.Earning;
import com.aahar.hotelpartner.entity.Wallet;
import com.aahar.hotelpartner.service.EarningService;
import com.aahar.hotelpartner.service.WalletService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/earnings")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class EarningController {

    private final EarningService earningService;
    private final WalletService walletService;

    @GetMapping("/hotel/{hotelId}")
    public ResponseEntity<List<Earning>> getEarningsByHotelId(@PathVariable String hotelId) {
        return ResponseEntity.ok(earningService.getEarningsByHotelId(hotelId));
    }

    @GetMapping("/hotel/{hotelId}/date-range")
    public ResponseEntity<List<Earning>> getEarningsByDateRange(
            @PathVariable String hotelId,
            @RequestParam LocalDate startDate,
            @RequestParam LocalDate endDate) {
        return ResponseEntity.ok(earningService.getEarningsByHotelIdAndDateRange(hotelId, startDate, endDate));
    }

    @PostMapping
    public ResponseEntity<Earning> createEarning(@RequestBody Earning earning) {
        return ResponseEntity.ok(earningService.createEarning(earning));
    }

    @GetMapping("/wallet/{hotelId}")
    public ResponseEntity<Wallet> getWallet(@PathVariable String hotelId) {
        Optional<Wallet> wallet = walletService.getWalletByHotelId(hotelId);
        return wallet.map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }
}
