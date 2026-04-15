import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/ride_item.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/simple_city_map.dart';
import '../../../auth/data/driver_session_store.dart';
import '../../../main_navigation/presentation/pages/main_navigation_page.dart';

class RideProgressPage extends StatefulWidget {
  const RideProgressPage({
    super.key,
    required this.ride,
  });

  final RideItem ride;

  @override
  State<RideProgressPage> createState() => _RideProgressPageState();
}

class _RideProgressPageState extends State<RideProgressPage> {
  final ApiClient _apiClient = ApiClient();
  bool _isBusy = false;
  String _status = 'pending';

  @override
  void initState() {
    super.initState();
    _acceptRide();
  }

  Future<void> _acceptRide() async {
    final token = await DriverSessionStore.token();
    if (token == null) {
      return;
    }

    try {
      await _apiClient.post('/rides/${widget.ride.id}/accept', token: token);
      if (mounted) {
        setState(() => _status = 'accepted');
      }
    } catch (_) {}
  }

  Future<void> _updateStatus(String status) async {
    final token = await DriverSessionStore.token();
    if (token == null) {
      return;
    }

    setState(() => _isBusy = true);

    try {
      await _apiClient.post(
        '/rides/${widget.ride.id}/status',
        token: token,
        body: {'status': status},
      );

      if (!mounted) {
        return;
      }

      setState(() => _status = status);

      if (status == 'completed') {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (_) => const MainNavigationPage(),
          ),
          (route) => false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  String get _buttonLabel {
    switch (_status) {
      case 'accepted':
        return 'لقد وصلت';
      case 'arrived':
        return 'بدء الرحلة';
      case 'on_trip':
        return 'إنهاء الرحلة';
      case 'completed':
        return 'العودة';
      default:
        return 'جارٍ قبول الرحلة...';
    }
  }

  String? get _nextStatus {
    switch (_status) {
      case 'accepted':
        return 'arrived';
      case 'arrived':
        return 'on_trip';
      case 'on_trip':
        return 'completed';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('تنفيذ الرحلة')),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SimpleCityMap(
                points: const [
                  SimpleMapPoint(
                    x: 0.25,
                    y: 0.35,
                    color: Colors.green,
                    icon: Icons.my_location_rounded,
                  ),
                  SimpleMapPoint(
                    x: 0.72,
                    y: 0.62,
                    color: Colors.redAccent,
                    icon: Icons.flag_rounded,
                  ),
                  SimpleMapPoint(
                    x: 0.44,
                    y: 0.48,
                    color: AppColors.accent,
                    icon: Icons.local_taxi_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      widget.ride.riderName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('من: ${widget.ride.pickupName}', textAlign: TextAlign.right),
                    const SizedBox(height: 6),
                    Text('إلى: ${widget.ride.destinationName}', textAlign: TextAlign.right),
                    const SizedBox(height: 10),
                    Text(
                      'القيمة: ${widget.ride.estimatedFare.toStringAsFixed(0)} جنيه',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _StepChip(label: 'قبول', active: _status != 'pending')),
                        const SizedBox(width: 8),
                        Expanded(child: _StepChip(label: 'وصول', active: _status == 'arrived' || _status == 'on_trip' || _status == 'completed')),
                        const SizedBox(width: 8),
                        Expanded(child: _StepChip(label: 'رحلة', active: _status == 'on_trip' || _status == 'completed')),
                        const SizedBox(width: 8),
                        Expanded(child: _StepChip(label: 'إنهاء', active: _status == 'completed')),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _isBusy || _nextStatus == null
                    ? null
                    : () => _updateStatus(_nextStatus!),
                child: Text(_isBusy ? 'جارٍ التحديث...' : _buttonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.label,
    required this.active,
  });

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: active ? AppColors.accent : AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: active ? AppColors.background : AppColors.textSecondary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
