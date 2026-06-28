package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.entity.Earning;
import com.aahar.hotelpartner.repository.EarningRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class EarningService {

    private final EarningRepository earningRepository;

    public List<Earning> getEarningsByHotelId(String hotelId) {
        return earningRepository.findByHotelIdOrderByCreatedAtDesc(hotelId);
    }

    public List<Earning> getEarningsByHotelIdAndDateRange(String hotelId, LocalDate startDate, LocalDate endDate) {
        LocalDateTime start = startDate.atStartOfDay();
        LocalDateTime end = endDate.atTime(LocalTime.MAX);
        return earningRepository.findByHotelIdAndCreatedAtBetween(hotelId, start, end);
    }

    public Earning createEarning(Earning earning) {
        return earningRepository.save(earning);
    }
}
