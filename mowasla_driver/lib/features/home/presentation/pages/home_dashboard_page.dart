import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/ride_item.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/driver_session_store.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import 'live_map_page.dart';
import 'ride_progress_page.dart';

class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({super.key});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  final ApiClient _apiClient = ApiClient();

  bool _isAvailable = true;
  bool _womenOnly = false;
  bool _isLoading = true;
  String? _errorMessage;
  List<RideItem> _rides = const [];

  @override
  void initState() {
    super.initState();
    _loadRides();
  }

  Future<void> _loadRides() async {
    final token = await DriverSessionStore.token();
    if (token == null) {
      setState(() {
        _errorMessage = 'سجل دخول السائق غير موجود';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiClient.get(
        '/rides/available',
        token: token,
        query: {'women_only': _womenOnly ? '1' : '0'},
      );

      setState(() {
        _rides = (response['rides'] as List<dynamic>)
            .map((item) => RideItem.fromJson(item as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } on ApiException catch (error) {
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            'مواصلة',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsPage(),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _loadRides,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'الحالة الحالية',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isAvailable
                                ? 'أنت متصل الآن وتستقبل الطلبات'
                                : 'أنت غير متصل الآن',
                            textAlign: TextAlign.right,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isAvailable,
                      onChanged: (value) => setState(() => _isAvailable = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('الرحلات القريبة'),
                      selected: !_womenOnly,
                      onSelected: (_) {
                        setState(() => _womenOnly = false);
                        _loadRides();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('رحلات السيدات'),
                      selected: _womenOnly,
                      onSelected: (_) {
                        setState(() => _womenOnly = true);
                        _loadRides();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _rides.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LiveMapPage(rides: _rides),
                          ),
                        );
                      },
                icon: const Icon(Icons.map_rounded),
                label: const Text('عرض الرحلات على الخريطة المحلية'),
              ),
              const SizedBox(height: 14),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_errorMessage != null)
                Center(child: Text(_errorMessage!))
              else if (_rides.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('لا توجد طلبات متاحة الآن'),
                  ),
                )
              else
                ..._rides.map(
                  (ride) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RideCard(
                      ride: ride,
                      onOpen: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RideProgressPage(ride: ride),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RideCard extends StatelessWidget {
  const _RideCard({
    required this.ride,
    required this.onOpen,
  });

  final RideItem ride;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            ride.riderName,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${ride.tripType} - ${ride.paymentMethod}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Text('من: ${ride.pickupName}', textAlign: TextAlign.right),
          const SizedBox(height: 6),
          Text('إلى: ${ride.destinationName}', textAlign: TextAlign.right),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Metric(title: 'المسافة', value: '${ride.distanceKm.toStringAsFixed(1)} كم'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Metric(title: 'السعر', value: '${ride.estimatedFare.toStringAsFixed(0)} جنيه'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onOpen,
              child: const Text('قبول الرحلة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
