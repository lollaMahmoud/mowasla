import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/ride_item.dart';
import '../../../../core/widgets/simple_city_map.dart';
import 'ride_progress_page.dart';

class LiveMapPage extends StatelessWidget {
  const LiveMapPage({
    super.key,
    required this.rides,
  });

  final List<RideItem> rides;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('الخريطة المحلية')),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              SimpleCityMap(
                height: 240,
                points: List.generate(rides.length, (index) {
                  final offset = (index + 1) / (rides.length + 1);
                  return SimpleMapPoint(
                    x: 0.18 + (offset * 0.62),
                    y: 0.22 + ((index % 3) * 0.22),
                    color: AppColors.accent,
                    icon: Icons.local_taxi_rounded,
                  );
                }),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: rides.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final ride = rides[index];
                    return ListTile(
                      tileColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Text(ride.riderName, textAlign: TextAlign.right),
                      subtitle: Text(
                        '${ride.pickupName} → ${ride.destinationName}',
                        textAlign: TextAlign.right,
                      ),
                      trailing: Text('${ride.estimatedFare.toStringAsFixed(0)} ج'),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RideProgressPage(ride: ride),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
