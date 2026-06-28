package com.aahar.hotelpartner.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class RealtimeEvent {
    private String type;
    private String hotelId;
    private Object payload;
    private LocalDateTime occurredAt;
}
