package com.aahar.hotelpartner.service;

import com.aahar.hotelpartner.dto.RealtimeEvent;
import lombok.RequiredArgsConstructor;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class RealtimeNotificationService {

    private final SimpMessagingTemplate messagingTemplate;

    public void publishHotelEvent(String hotelId, String type, Object payload) {
        RealtimeEvent event = new RealtimeEvent(type, hotelId, payload, LocalDateTime.now());
        messagingTemplate.convertAndSend("/topic/hotels/" + hotelId + "/events", event);
        messagingTemplate.convertAndSend("/topic/hotels/" + hotelId + "/" + type.toLowerCase(), event);
    }
}
