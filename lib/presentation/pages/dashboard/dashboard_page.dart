import 'dart:async';

import 'package:aahar_hotel_partner/core/constants/app_colors.dart';
import 'package:aahar_hotel_partner/core/constants/app_constants.dart';
import 'package:aahar_hotel_partner/core/realtime/realtime_service.dart';
import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String hotelName = 'Your Hotel';
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic> _stats = {};
  Map<String, dynamic> _dailyRevenue = {};
  List<dynamic> _recentOrders = [];
  final RealtimeService _realtimeService = RealtimeService();
  StreamSubscription<Map<String, dynamic>>? _realtimeSubscription;
  String? _hotelId;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _realtimeSubscription?.cancel();
    _realtimeService.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final prefs = await SharedPreferences.getInstance();
    final hotelId = prefs.getString('hotel_id');
    final token = prefs.getString(AppConstants.tokenKey);
    hotelName = prefs.getString('hotel_name') ?? 'Your Hotel';
    _hotelId = hotelId;
    _connectRealtime();

    if (hotelId == null || hotelId.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Login again to load your hotel data.';
      });
      return;
    }

    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          headers: {
            'Content-Type': AppConstants.contentType,
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );

      final responses = await Future.wait([
        dio.get('/analytics/dashboard/$hotelId'),
        dio.get(
          '/analytics/daily-revenue/$hotelId',
          queryParameters: {'days': 7},
        ),
        dio.get('/orders/hotel/$hotelId'),
      ]);

      final orders = responses[2].data is List
          ? responses[2].data as List
          : <dynamic>[];

      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(responses[0].data as Map);
        _dailyRevenue = Map<String, dynamic>.from(responses[1].data as Map);
        _recentOrders = orders.take(3).toList();
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load dashboard data.';
      });
    }
  }

  void _connectRealtime() {
    final hotelId = _hotelId;
    if (hotelId == null || hotelId.isEmpty || _realtimeSubscription != null) {
      return;
    }

    _realtimeSubscription = _realtimeService.events.listen((event) {
      final type = event['type']?.toString();
      if (type == 'ORDERS' || type == 'DASHBOARD' || type == 'INVENTORY') {
        _loadDashboardData();
      }
    });
    _realtimeService.connect(hotelId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hotelName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text('Welcome back!', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadDashboardData();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: _isLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                )
              : _errorMessage != null
              ? _buildMessage(_errorMessage!)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        _buildStatCard(
                          'Total Orders',
                          _numberText(_stats['totalOrders']),
                          Icons.receipt,
                          AppColors.primary,
                        ),
                        _buildStatCard(
                          "Today's Revenue",
                          _moneyText(_stats['todayRevenue']),
                          Icons.currency_rupee,
                          AppColors.success,
                        ),
                        _buildStatCard(
                          'Total Menu Items',
                          _numberText(_stats['totalMenuItems']),
                          Icons.restaurant_menu,
                          AppColors.secondary,
                        ),
                        _buildStatCard(
                          'Pending Orders',
                          _numberText(_stats['pendingOrders']),
                          Icons.pending_actions,
                          AppColors.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildRevenueCard(),
                    const SizedBox(height: 24),
                    _buildRecentOrdersCard(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Revenue',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _revenueValues.isEmpty
                ? _buildMessage('No revenue data yet.')
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: _chartMaxY,
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final labels = _revenueLabels;
                              final index = value.toInt();
                              if (index < 0 || index >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  labels[index],
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                'Rs.${(value / 1000).toInt()}k',
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: _revenueValues
                          .asMap()
                          .entries
                          .map(
                            (entry) => _buildBarGroup(entry.key, entry.value),
                          )
                          .toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrdersCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Orders',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (_recentOrders.isEmpty)
            _buildMessage('No recent orders yet.')
          else
            ..._recentOrders.map(_buildOrderItem),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.lightText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.lightTextSecondary),
        ),
      ),
    );
  }

  Widget _buildOrderItem(dynamic order) {
    final data = Map<String, dynamic>.from(order as Map);
    final status = data['status']?.toString() ?? '';
    final color = _statusColor(status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.receipt, color: AppColors.primary),
        ),
        title: Text(
          _textOrFallback(data['customerName'], 'Customer'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(_moneyText(data['totalAmount'])),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _statusLabel(status),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.primary,
          width: 20,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  BoxDecoration get _panelDecoration {
    return BoxDecoration(
      color: AppColors.lightSurface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  List<String> get _revenueLabels {
    final formatter = DateFormat('E');
    return _sortedRevenueEntries
        .map((entry) => formatter.format(DateTime.parse(entry.key)))
        .toList();
  }

  List<double> get _revenueValues =>
      _sortedRevenueEntries.map((entry) => _toDouble(entry.value)).toList();

  List<MapEntry<String, dynamic>> get _sortedRevenueEntries {
    final entries = _dailyRevenue.entries.toList();
    entries.sort((a, b) => a.key.compareTo(b.key));
    return entries;
  }

  double get _chartMaxY {
    final values = _revenueValues;
    if (values.isEmpty) return 100;
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    return maxValue <= 0 ? 100 : maxValue * 1.25;
  }

  String _numberText(dynamic value) =>
      NumberFormat.decimalPattern().format(_toDouble(value).round());

  String _moneyText(dynamic value) =>
      'Rs.${NumberFormat.decimalPattern().format(_toDouble(value).round())}';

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
