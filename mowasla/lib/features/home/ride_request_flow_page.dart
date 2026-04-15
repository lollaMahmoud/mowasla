import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/models/driver_offer.dart';
import '../../core/models/ride_summary.dart';
import '../../core/network/api_client.dart';
import '../auth/data/rider_session_store.dart';

class RideRequestData {
  const RideRequestData({
    required this.ride,
    required this.pickup,
    required this.destination,
    required this.tripDetails,
    required this.insideCity,
    required this.oneWay,
    required this.tripTypeLabel,
    required this.vehicleLabel,
    required this.paymentLabel,
    required this.driverOffers,
  });

  final RideSummary ride;
  final String pickup;
  final String destination;
  final String tripDetails;
  final bool insideCity;
  final bool oneWay;
  final String tripTypeLabel;
  final String vehicleLabel;
  final String paymentLabel;
  final List<DriverOffer> driverOffers;
}

class RideRequestFlowPage extends StatefulWidget {
  const RideRequestFlowPage({
    super.key,
    required this.requestData,
  });

  final RideRequestData requestData;

  @override
  State<RideRequestFlowPage> createState() => _RideRequestFlowPageState();
}

enum _TripStage {
  searching,
  driverAssigned,
  arrived,
  onTrip,
  completed,
}

class _RideRequestFlowPageState extends State<RideRequestFlowPage> {
  final ApiClient _apiClient = ApiClient();
  Timer? _stageTimer;

  late RideSummary _ride;
  DriverOffer? _selectedDriver;
  _TripStage _tripStage = _TripStage.searching;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _ride = widget.requestData.ride;
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    super.dispose();
  }

  Future<void> _assignDriver(DriverOffer offer) async {
    final token = await RiderSessionStore.token();
    if (token == null) {
      return;
    }

    setState(() => _isBusy = true);

    try {
      final response = await _apiClient.post(
        '/rides/${_ride.id}/assign-driver',
        token: token,
        body: {'driver_id': offer.id},
      );

      _ride = RideSummary.fromJson(response['ride'] as Map<String, dynamic>);
      _selectedDriver = offer;
      setState(() => _tripStage = _TripStage.driverAssigned);
      _scheduleStageAdvances(token);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  void _scheduleStageAdvances(String token) {
    _stageTimer?.cancel();

    Future<void> advance(_TripStage nextStage, String status) async {
      await _apiClient.post(
        '/rides/${_ride.id}/status',
        token: token,
        body: {'status': status},
      );
      if (!mounted) {
        return;
      }
      setState(() => _tripStage = nextStage);
    }

    _stageTimer = Timer(const Duration(seconds: 5), () async {
      await advance(_TripStage.arrived, 'arrived');
      _stageTimer = Timer(const Duration(seconds: 5), () async {
        await advance(_TripStage.onTrip, 'on_trip');
        _stageTimer = Timer(const Duration(seconds: 5), () async {
          await advance(_TripStage.completed, 'completed');
        });
      });
    });
  }

  String get _stageTitle {
    switch (_tripStage) {
      case _TripStage.searching:
        return 'اختر الكابتن المناسب لرحلتك';
      case _TripStage.driverAssigned:
        return 'تم تأكيد السائق وهو في الطريق إليك';
      case _TripStage.arrived:
        return 'السائق وصل إلى نقطة الالتقاط';
      case _TripStage.onTrip:
        return 'الرحلة بدأت بالفعل';
      case _TripStage.completed:
        return 'انتهت الرحلة بنجاح';
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = _selectedDriver;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        title: const Text('متابعة الرحلة'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF151515),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF2A2A2A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _stageTitle,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SummaryRow(label: 'من', value: widget.requestData.pickup),
                  _SummaryRow(
                    label: 'إلى',
                    value: widget.requestData.destination,
                  ),
                  _SummaryRow(
                    label: 'المبلغ المتوقع',
                    value: '${_ride.estimatedFare.toStringAsFixed(0)} جنيه',
                  ),
                  _SummaryRow(
                    label: 'نوع الرحلة',
                    value: widget.requestData.tripTypeLabel,
                  ),
                  _SummaryRow(
                    label: 'الدفع',
                    value: widget.requestData.paymentLabel,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_tripStage == _TripStage.searching)
              Expanded(
                child: ListView.separated(
                  itemCount: widget.requestData.driverOffers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = widget.requestData.driverOffers[index];
                    return _DriverCard(
                      offer: item,
                      isBusy: _isBusy,
                      onConfirm: () => _assignDriver(item),
                    );
                  },
                ),
              )
            else
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101010),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF2A2A2A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (offer != null) ...[
                        Text(
                          offer.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${offer.vehicleModel ?? offer.vehicleType ?? 'مركبة'} - ${offer.plateNumber ?? '-'}',
                          style: const TextStyle(color: Color(0xFFB7B7B7)),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _StageProgress(stage: _tripStage),
                      const Spacer(),
                      if (_tripStage == _TripStage.completed)
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('العودة للرئيسية'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({
    required this.offer,
    required this.isBusy,
    required this.onConfirm,
  });

  final DriverOffer offer;
  final bool isBusy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            offer.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${offer.vehicleModel ?? offer.vehicleType ?? 'مركبة'} - ${offer.plateNumber ?? '-'}',
            style: const TextStyle(color: Color(0xFFB7B7B7)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricBox(
                  title: 'يبعد',
                  value: '${offer.distanceKm.toStringAsFixed(1)} كم',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricBox(
                  title: 'الوصول خلال',
                  value: '${offer.etaMinutes} دقيقة',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricBox(
                  title: 'السعر',
                  value: '${offer.fare.toStringAsFixed(0)} جنيه',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isBusy ? null : onConfirm,
              child: Text(isBusy ? 'جارٍ التأكيد...' : 'تأكيد هذا السائق'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFFF8A2B),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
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
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(color: Color(0xFF9A9A9A), fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _StageProgress extends StatelessWidget {
  const _StageProgress({required this.stage});

  final _TripStage stage;

  @override
  Widget build(BuildContext context) {
    final stages = [
      ('قبول', _TripStage.driverAssigned),
      ('الوصول', _TripStage.arrived),
      ('الرحلة', _TripStage.onTrip),
      ('الإنهاء', _TripStage.completed),
    ];

    int activeIndex;
    switch (stage) {
      case _TripStage.searching:
        activeIndex = -1;
      case _TripStage.driverAssigned:
        activeIndex = 0;
      case _TripStage.arrived:
        activeIndex = 1;
      case _TripStage.onTrip:
        activeIndex = 2;
      case _TripStage.completed:
        activeIndex = 3;
    }

    return Row(
      children: List.generate(stages.length, (index) {
        final isActive = index <= activeIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: index == stages.length - 1 ? 0 : 8),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFFFF8A2B) : const Color(0xFF232323),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                stages[index].$1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isActive ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
