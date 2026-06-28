import 'package:aahar_hotel_partner/core/constants/app_colors.dart';
import 'package:aahar_hotel_partner/core/constants/app_constants.dart';
import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  int _selectedPeriod = 0;
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic> _revenue = {};

  final List<_PeriodOption> _periods = const [
    _PeriodOption('Daily', 7),
    _PeriodOption('Weekly', 14),
    _PeriodOption('Monthly', 30),
  ];

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    final prefs = await SharedPreferences.getInstance();
    final hotelId = prefs.getString('hotel_id');
    final token = prefs.getString(AppConstants.tokenKey);

    if (hotelId == null || hotelId.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Login again to load analytics.';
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
      final response = await dio.get(
        '/analytics/daily-revenue/$hotelId',
        queryParameters: {'days': _periods[_selectedPeriod].days},
      );

      if (!mounted) return;
      setState(() {
        _revenue = Map<String, dynamic>.from(response.data as Map);
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load analytics.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadAnalytics();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAnalytics,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: _periods.asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(entry.value.label),
                      selected: _selectedPeriod == entry.key,
                      onSelected: (_) {
                        setState(() {
                          _selectedPeriod = entry.key;
                          _isLoading = true;
                        });
                        _loadAnalytics();
                      },
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: _selectedPeriod == entry.key
                            ? Colors.white
                            : AppColors.lightText,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                ),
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
                          const Text(
                            'Revenue Overview',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _moneyText(_totalRevenue),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 220,
                            child: _spots.isEmpty
                                ? _buildMessage('No revenue data yet.')
                                : LineChart(
                                    LineChartData(
                                      minY: 0,
                                      maxY: _chartMaxY,
                                      gridData: const FlGridData(show: false),
                                      titlesData: FlTitlesData(
                                        rightTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                        topTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: false,
                                          ),
                                        ),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 32,
                                            getTitlesWidget: (value, meta) {
                                              final labels = _labels;
                                              final index = value.toInt();
                                              if (index < 0 ||
                                                  index >= labels.length ||
                                                  index.isOdd) {
                                                return const SizedBox.shrink();
                                              }
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 8,
                                                ),
                                                child: Text(
                                                  labels[index],
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                  ),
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
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      borderData: FlBorderData(show: false),
                                      lineBarsData: [
                                        LineChartBarData(
                                          spots: _spots,
                                          isCurved: true,
                                          color: AppColors.primary,
                                          barWidth: 3,
                                          belowBarData: BarAreaData(
                                            show: true,
                                            color: AppColors.primary.withValues(
                                              alpha: 0.2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.lightTextSecondary),
        ),
      ),
    );
  }

  List<MapEntry<String, dynamic>> get _sortedEntries {
    final entries = _revenue.entries.toList();
    entries.sort((a, b) => a.key.compareTo(b.key));
    return entries;
  }

  List<FlSpot> get _spots {
    return _sortedEntries
        .asMap()
        .entries
        .map(
          (entry) => FlSpot(entry.key.toDouble(), _toDouble(entry.value.value)),
        )
        .toList();
  }

  List<String> get _labels {
    final formatter = DateFormat(
      _periods[_selectedPeriod].days > 14 ? 'MMMd' : 'E',
    );
    return _sortedEntries
        .map((entry) => formatter.format(DateTime.parse(entry.key)))
        .toList();
  }

  double get _totalRevenue =>
      _sortedEntries.fold(0, (sum, entry) => sum + _toDouble(entry.value));

  double get _chartMaxY {
    final values = _sortedEntries
        .map((entry) => _toDouble(entry.value))
        .toList();
    if (values.isEmpty) return 100;
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    return maxValue <= 0 ? 100 : maxValue * 1.25;
  }

  String _moneyText(dynamic value) =>
      'Rs.${NumberFormat.decimalPattern().format(_toDouble(value).round())}';

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class _PeriodOption {
  final String label;
  final int days;

  const _PeriodOption(this.label, this.days);
}
