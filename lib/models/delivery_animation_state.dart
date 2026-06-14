import 'dart:math' as math;
import 'package:flutter/animation.dart';

class DeliveryAnimationState {
  const DeliveryAnimationState({
    required this.routeProgress,
    required this.timelineProgress,
    required this.mapOpacity,
    required this.packageOpacity,
    required this.confirmedOpacity,
    required this.packedOpacity,
    required this.deliveredOpacity,
    required this.packageLift,
    required this.packageBob,
    required this.packageScale,
    required this.confirmedStampProgress,
    required this.packedMoveProgress,
    required this.scannerPulse,
    required this.mapScale,
    required this.arrivalGlow,
    required this.deliveredStampProgress,
    required this.stageIndex,
    required this.statusLabel,
  });

  final double routeProgress;
  final double timelineProgress;
  final double mapOpacity;
  final double packageOpacity;
  final double confirmedOpacity;
  final double packedOpacity;
  final double deliveredOpacity;
  final double packageLift;
  final double packageBob;
  final double packageScale;
  final double confirmedStampProgress;
  final double packedMoveProgress;
  final double scannerPulse;
  final double mapScale;
  final double arrivalGlow;
  final double deliveredStampProgress;
  final int stageIndex;
  final String statusLabel;

  factory DeliveryAnimationState.from(double value) {
    final packageIn = _interval(value, 0.00, 0.10);
    final confirmedIn = _interval(value, 0.12, 0.18);
    final confirmedOut = 1 - _interval(value, 0.24, 0.28);
    final packedIn = _interval(value, 0.31, 0.34);
    final packedOut = 1 - _interval(value, 0.39, 0.43);
    final mapIn = _interval(value, 0.42, 0.48);
    final route = _interval(value, 0.42, 0.82);
    final delivered = _interval(value, 0.82, 0.86);
    final confirmedStamp = _interval(value, 0.13, 0.21);
    final packedMove = _interval(value, 0.31, 0.43);
    final arriving = _interval(value, 0.68, 0.84);
    final deliveredStamp = _interval(value, 0.83, 0.90);

    final mapOpacity = value < 0.42
        ? 0.0
        : value < 0.78
        ? mapIn
        : 1 - _interval(value, 0.78, 0.82);
    final packageOpacity = value < 0.12
        ? 1.0
        : value > 0.25 && value < 0.84
        ? 0.0
        : value < 0.25
        ? 1 - _interval(value, 0.12, 0.18)
        : value < 0.84
        ? _interval(value, 0.82, 0.83)
        : 0.0;
    final confirmedOpacity = (confirmedIn * confirmedOut).clamp(0.0, 1.0);
    final packedOpacity = (packedIn * packedOut).clamp(0.0, 1.0);

    final timelineProgress = value < 0.25
        ? 0.0
        : value < 0.42
        ? Curves.easeInOut.transform(_interval(value, 0.25, 0.42)) * 0.2
        : value < 0.52
        ? 0.2 + Curves.easeInOut.transform(_interval(value, 0.42, 0.52)) * 0.2
        : value < 0.68
        ? 0.4 + Curves.easeInOut.transform(_interval(value, 0.52, 0.68)) * 0.2
        : value < 0.84
        ? 0.6 + Curves.easeInOut.transform(_interval(value, 0.68, 0.84)) * 0.2
        : 0.8 + Curves.easeInOut.transform(_interval(value, 0.84, 0.94)) * 0.2;
    final stageIndex = value < 0.25
        ? 0
        : value < 0.42
        ? 1
        : value < 0.52
        ? 2
        : value < 0.68
        ? 3
        : value < 0.84
        ? 4
        : 5;

    return DeliveryAnimationState(
      routeProgress: Curves.easeInOutCubic.transform(route),
      timelineProgress: timelineProgress.clamp(0.0, 1.0),
      mapOpacity: mapOpacity.clamp(0.0, 1.0),
      packageOpacity: packageOpacity.clamp(0.0, 1.0),
      confirmedOpacity: confirmedOpacity,
      packedOpacity: packedOpacity,
      deliveredOpacity: delivered.clamp(0.0, 1.0),
      packageLift: Curves.easeOutBack.transform(packageIn),
      packageBob: math.sin(value * math.pi * 22) * 2.0,
      packageScale: 0.92 + Curves.easeOutBack.transform(packageIn) * 0.08,
      confirmedStampProgress: confirmedStamp.clamp(0.0, 1.0),
      packedMoveProgress: packedMove.clamp(0.0, 1.0),
      scannerPulse: (math.sin(value * math.pi * 18) + 1) / 2,
      mapScale: 1 + Curves.easeInOut.transform(arriving) * 0.10,
      arrivalGlow:
          Curves.easeInOut.transform(arriving) *
          ((math.sin(value * math.pi * 16) + 1) / 2),
      deliveredStampProgress: deliveredStamp.clamp(0.0, 1.0),
      stageIndex: stageIndex,
      statusLabel: value < 0.25
          ? 'Confirmed'
          : value < 0.42
          ? 'Packed'
          : value < 0.52
          ? 'Assigned'
          : value < 0.68
          ? 'Transit'
          : value < 0.84
          ? 'Arriving'
          : 'Delivered',
    );
  }

  static double _interval(double value, double begin, double end) {
    return ((value - begin) / (end - begin)).clamp(0.0, 1.0);
  }
}
