package com.aahar.hotelpartner.repository;

import com.aahar.hotelpartner.entity.Wallet;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface WalletRepository extends JpaRepository<Wallet, String> {
    Optional<Wallet> findByHotelId(String hotelId);
}
