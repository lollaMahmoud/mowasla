import 'package:flutter/material.dart';

@immutable
class VehicleSettingsData {
  const VehicleSettingsData({
    required this.vehicleTypeIndex,
    required this.serviceRangeIndex,
    required this.plateNumber,
    required this.model,
    required this.color,
    this.vehicleFrontImagePath,
    this.vehicleBackImagePath,
    this.vehicleLicenseImagePath,
  });

  final int vehicleTypeIndex;
  final int serviceRangeIndex;
  final String plateNumber;
  final String model;
  final String color;
  final String? vehicleFrontImagePath;
  final String? vehicleBackImagePath;
  final String? vehicleLicenseImagePath;

  VehicleSettingsData copyWith({
    int? vehicleTypeIndex,
    int? serviceRangeIndex,
    String? plateNumber,
    String? model,
    String? color,
    String? vehicleFrontImagePath,
    String? vehicleBackImagePath,
    String? vehicleLicenseImagePath,
  }) {
    return VehicleSettingsData(
      vehicleTypeIndex: vehicleTypeIndex ?? this.vehicleTypeIndex,
      serviceRangeIndex: serviceRangeIndex ?? this.serviceRangeIndex,
      plateNumber: plateNumber ?? this.plateNumber,
      model: model ?? this.model,
      color: color ?? this.color,
      vehicleFrontImagePath:
          vehicleFrontImagePath ?? this.vehicleFrontImagePath,
      vehicleBackImagePath: vehicleBackImagePath ?? this.vehicleBackImagePath,
      vehicleLicenseImagePath:
          vehicleLicenseImagePath ?? this.vehicleLicenseImagePath,
    );
  }
}

abstract final class VehicleSettingsStore {
  static final ValueNotifier<VehicleSettingsData> notifier =
      ValueNotifier<VehicleSettingsData>(
        const VehicleSettingsData(
          vehicleTypeIndex: 0,
          serviceRangeIndex: 1,
          plateNumber: 'أ ب ج 4321',
          model: 'تويوتا كورولا 2023',
          color: 'أبيض لؤلؤي',
          vehicleFrontImagePath: null,
          vehicleBackImagePath: null,
          vehicleLicenseImagePath: null,
        ),
      );
}
