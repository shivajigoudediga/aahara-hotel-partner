import 'dart:async';

import 'package:aahar_hotel_partner/core/constants/app_colors.dart';
import 'package:aahar_hotel_partner/core/constants/app_constants.dart';
import 'package:aahar_hotel_partner/core/realtime/realtime_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  int _selectedTab = 0;
  bool _isLoading = true;
  String? _errorMessage;
  String? _hotelId;
  String? _token;
  List<dynamic> _orders = [];
  final RealtimeService _realtimeService = RealtimeService();
  StreamSubscription<Map<String, dynamic>>? _realtimeSubscription;

  final List<_OrderTab> _tabs = const [
    _OrderTab('Pending', 'NEW_ORDER'),
    _OrderTab('Accepted', 'ACCEPTED'),
    _OrderTab('Preparing', 'PREPARING'),
    _OrderTab('Ready', 'READY_FOR_PICKUP'),
    _OrderTab('Delivered', 'DELIVERED'),
    _OrderTab('Cancelled', 'CANCELLED'),
  ];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _realtimeSubscription?.cancel();
    _realtimeService.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    _hotelId = prefs.getString('hotel_id');
    _token = prefs.getString(AppConstants.tokenKey);
    _connectRealtime();

    if (_hotelId == null || _hotelId!.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Login again to load orders.';
      });
      return;
    }

    try {
      final response = await _dio.get('/orders/hotel/$_hotelId');
      if (!mounted) return;
      setState(() {
        _orders = response.data is List ? response.data as List : <dynamic>[];
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load orders.';
      });
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await _dio.put(
        '/orders/$orderId/status',
        queryParameters: {'status': status},
      );
      await _loadOrders();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update order status.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Dio get _dio {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        headers: {
          'Content-Type': AppConstants.contentType,
          if (_token != null) 'Authorization': 'Bearer $_token',
        },
      ),
    );
  }

  void _connectRealtime() {
    final hotelId = _hotelId;
    if (hotelId == null || hotelId.isEmpty || _realtimeSubscription != null) {
      return;
    }

    _realtimeSubscription = _realtimeService.events.listen((event) {
      final type = event['type']?.toString();
      if (type == 'ORDERS' || type == 'DASHBOARD') {
        _loadOrders();
      }
    });
    _realtimeService.connect(hotelId);
  }

  List<dynamic> get _visibleOrders {
    final status = _tabs[_selectedTab].status;
    return _orders.where((order) {
      final data = Map<String, dynamic>.from(order as Map);
      return data['status']?.toString() == status;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadOrders();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tabs.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ChoiceChip(
                    label: Text(_tabs[index].label),
                    selected: _selectedTab == index,
                    onSelected: (_) => setState(() => _selectedTab = index),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: _selectedTab == index
                          ? Colors.white
                          : AppColors.lightText,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadOrders,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                  ? _buildMessage(_errorMessage!)
                  : _visibleOrders.isEmpty
                  ? _buildMessage(
                      'No ${_tabs[_selectedTab].label.toLowerCase()} orders.',
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _visibleOrders.length,
                      itemBuilder: (context, index) {
                        return _buildOrderCard(
                          Map<String, dynamic>.from(
                            _visibleOrders[index] as Map,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? '';
    final statusColor = _statusColor(status);
    final orderId = order['id']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    orderId.isEmpty
                        ? 'Order'
                        : '#${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(status),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _textOrFallback(order['customerName'], 'Customer'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _itemNames(order['items'])
                  .map(
                    (item) => Chip(
                      label: Text(item, style: const TextStyle(fontSize: 12)),
                      backgroundColor: AppColors.lightBackground,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _moneyText(order['totalAmount']),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  _timeText(order['createdAt']),
                  style: const TextStyle(color: AppColors.lightTextSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_primaryActionFor(status) != null || status == 'NEW_ORDER')
              Row(
                children: [
                  if (status == 'NEW_ORDER') ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _updateOrderStatus(orderId, 'CANCELLED'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.cancelled),
                          foregroundColor: AppColors.cancelled,
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (_primaryActionFor(status) != null)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _updateOrderStatus(
                          orderId,
                          _primaryActionFor(status)!.$2,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(_primaryActionFor(status)!.$1),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.lightTextSecondary),
            ),
          ),
        ),
      ],
    );
  }

  List<String> _itemNames(dynamic items) {
    if (items is! List || items.isEmpty) return ['No items'];
    return items.map((item) {
      final data = Map<String, dynamic>.from(item as Map);
      final name = _textOrFallback(data['name'], 'Item');
      final quantity = data['quantity'];
      return quantity == null ? name : '$name x$quantity';
    }).toList();
  }

  String _moneyText(dynamic value) =>
      'Rs.${NumberFormat.decimalPattern().format(_toDouble(value).round())}';

  String _timeText(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '');
    if (date == null) return '';
    return DateFormat('hh:mm a').format(date);
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _textOrFallback(dynamic value, String fallback) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'NEW_ORDER':
        return 'Pending';
      case 'READY_FOR_PICKUP':
        return 'Ready';
      default:
        return status
            .replaceAll('_', ' ')
            .toLowerCase()
            .split(' ')
            .map((word) {
              if (word.isEmpty) return word;
              return '${word[0].toUpperCase()}${word.substring(1)}';
            })
            .join(' ');
    }
  }

  (String, String)? _primaryActionFor(String status) {
    switch (status) {
      case 'NEW_ORDER':
        return ('Accept', 'ACCEPTED');
      case 'ACCEPTED':
        return ('Start Preparing', 'PREPARING');
      case 'PREPARING':
        return ('Mark Ready', 'READY_FOR_PICKUP');
      case 'READY_FOR_PICKUP':
        return ('Picked Up', 'PICKED_UP');
      case 'PICKED_UP':
        return ('Delivered', 'DELIVERED');
      default:
        return null;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'NEW_ORDER':
        return AppColors.pending;
      case 'ACCEPTED':
        return AppColors.accepted;
      case 'PREPARING':
        return AppColors.preparing;
      case 'READY_FOR_PICKUP':
        return AppColors.ready;
      case 'DELIVERED':
        return AppColors.delivered;
      case 'CANCELLED':
        return AppColors.cancelled;
      default:
        return AppColors.lightTextSecondary;
    }
  }
}

class _OrderTab {
  final String label;
  final String status;

  const _OrderTab(this.label, this.status);
}
