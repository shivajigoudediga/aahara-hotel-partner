package com.aahar.hotelpartner.security;

import com.aahar.hotelpartner.repository.HotelRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

    private final HotelRepository hotelRepository;

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        return hotelRepository.findByEmail(email)
                .map(hotel -> User.builder()
                        .username(hotel.getEmail())
                        .password(hotel.getPassword())
                        .authorities("HOTEL_PARTNER")
                        .build())
                .orElseThrow(() -> new UsernameNotFoundException("Hotel not found with email: " + email));
    }
}
