package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Wallet;
import com.aahar.hotelpartner.repository.WalletRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class WalletService {

    private final WalletRepository walletRepository;

    public Wallet getOrCreateWallet(String hotelId) {
        return walletRepository.findByHotelId(hotelId)
                .orElseGet(() -> {
                    Wallet wallet = new Wallet();
                    wallet.setHotelId(hotelId);
                    wallet.setBalance(0.0);
                    return walletRepository.save(wallet);
                });
    }

    public Optional<Wallet> getWalletByHotelId(String hotelId) {
        return walletRepository.findByHotelId(hotelId);
    }

    public Wallet updateBalance(String hotelId, Double amount) {
        Wallet wallet = getOrCreateWallet(hotelId);
        wallet.setBalance(wallet.getBalance() + amount);
        return walletRepository.save(wallet);
    }
}
