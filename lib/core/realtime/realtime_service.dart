import 'dart:async';
import 'dart:convert';

import 'package:aahar_hotel_partner/core/constants/app_constants.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

class RealtimeService {
  StompClient? _client;
  final StreamController<Map<String, dynamic>> _eventsController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get events => _eventsController.stream;

  bool get isConnected => _client?.connected == true;

  void connect(String hotelId) {
    if (hotelId.isEmpty || isConnected) return;

    _client = StompClient(
      config: StompConfig.sockJS(
        url: AppConstants.websocketUrl,
        reconnectDelay: const Duration(seconds: 5),
        onConnect: (frame) {
          _client?.subscribe(
            destination: '/topic/hotels/$hotelId/events',
            callback: (frame) {
              final body = frame.body;
              if (body == null || body.isEmpty) return;
              final decoded = jsonDecode(body);
              if (decoded is Map) {
                _eventsController.add(Map<String, dynamic>.from(decoded));
              }
            },
          );
        },
        onWebSocketError: (_) {},
        onStompError: (_) {},
      ),
    );

    _client?.activate();
  }

  void disconnect() {
    _client?.deactivate();
    _client = null;
  }

  void dispose() {
    disconnect();
    _eventsController.close();
  }
}
