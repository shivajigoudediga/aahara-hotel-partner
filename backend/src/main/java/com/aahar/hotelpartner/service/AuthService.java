package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.dto.AuthenticationRequest;
import com.aahar.hotelpartner.dto.AuthenticationResponse;
import com.aahar.hotelpartner.dto.RegisterHotelRequest;
import com.aahar.hotelpartner.entity.Hotel;
import com.aahar.hotelpartner.repository.HotelRepository;
import com.aahar.hotelpartner.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final HotelRepository hotelRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;

    public AuthenticationResponse register(RegisterHotelRequest request) {
        Hotel hotel = new Hotel();
        hotel.setName(request.getName());
        hotel.setOwnerName(request.getOwnerName());
        hotel.setPhoneNumber(request.getPhoneNumber());
        hotel.setEmail(request.getEmail());
        hotel.setPassword(passwordEncoder.encode(request.getPassword()));
        hotel.setAddress(request.getAddress());
        hotel.setGstNumber(request.getGstNumber());
        hotel.setFssaiLicenseNumber(request.getFssaiLicenseNumber());
        hotel = hotelRepository.save(hotel);

        String jwtToken = jwtService.generateToken(User.builder()
                .username(hotel.getEmail())
                .password(hotel.getPassword())
                .authorities("HOTEL_PARTNER")
                .build());

        return AuthenticationResponse.builder()
                .token(jwtToken)
                .hotelId(hotel.getId())
                .hotelName(hotel.getName())
                .build();
    }

    public AuthenticationResponse authenticate(AuthenticationRequest request) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getEmail(), request.getPassword())
        );

        Hotel hotel = hotelRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("Hotel not found"));

        String jwtToken = jwtService.generateToken(User.builder()
                .username(hotel.getEmail())
                .password(hotel.getPassword())
                .authorities("HOTEL_PARTNER")
                .build());

        return AuthenticationResponse.builder()
                .token(jwtToken)
                .hotelId(hotel.getId())
                .hotelName(hotel.getName())
                .build();
    }
}
