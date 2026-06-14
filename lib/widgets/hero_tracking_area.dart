import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';
import 'package:delivery_tracking_flutter/models/delivery_animation_state.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/hero_background.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/map_graphic.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/parcel_graphic.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/stamp_graphic.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/scanner_graphic.dart';

class HeroTrackingArea extends StatelessWidget {
  const HeroTrackingArea({
    super.key,
    required this.state,
    required this.isPlaying,
    required this.onPlayPauseToggle,
  });

  final DeliveryAnimationState state;
  final bool isPlaying;
  final VoidCallback onPlayPauseToggle;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background wash & grid lines
          const CustomPaint(painter: HeroBackgroundPainter()),
          
          // Map simulation layer
          AnimatedOpacity(
            opacity: state.mapOpacity,
            duration: const Duration(milliseconds: 120),
            child: Transform.scale(
              scale: state.mapScale,
              alignment: const Alignment(0.72, -0.72),
              child: CustomPaint(
                painter: MapPainter(
                  progress: state.routeProgress,
                  arrivalGlow: state.arrivalGlow,
                ),
              ),
            ),
          ),
          
          // Basic floating parcel layer
          AnimatedOpacity(
            opacity: state.packageOpacity,
            duration: const Duration(milliseconds: 160),
            child: Transform.translate(
              offset: Offset(0, -12 * state.packageLift + state.packageBob),
              child: Transform.scale(
                scale: state.packageScale,
                child: const Center(
                  child: SizedBox(
                    width: 156,
                    height: 142,
                    child: ParcelGraphic(),
                  ),
                ),
              ),
            ),
          ),
          
          // Confirmed stamp parcel layer
          AnimatedOpacity(
            opacity: state.confirmedOpacity,
            duration: const Duration(milliseconds: 100),
            child: Center(
              child: SizedBox(
                width: 210,
                height: 160,
                child: StampedParcelGraphic(
                  stampLabel: 'CONFIRMED',
                  progress: state.confirmedStampProgress,
                ),
              ),
            ),
          ),
          
          // Conveyer scanner layer
          AnimatedOpacity(
            opacity: state.packedOpacity,
            duration: const Duration(milliseconds: 100),
            child: Center(
              child: SizedBox(
                width: double.infinity,
                height: 230,
                child: PackedScannerGraphic(
                  progress: state.packedMoveProgress,
                  scannerPulse: state.scannerPulse,
                ),
              ),
            ),
          ),
          
          // Delivered stamp parcel layer
          AnimatedOpacity(
            opacity: state.deliveredOpacity,
            duration: const Duration(milliseconds: 120),
            child: Center(
              child: SizedBox(
                width: 210,
                height: 160,
                child: StampedParcelGraphic(
                  stampLabel: 'DELIVERED',
                  progress: state.deliveredStampProgress,
                ),
              ),
            ),
          ),

          // Glassmorphic Play/Pause Button overlay
          Positioned(
            top: 48,
            right: 20,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPlayPauseToggle,
                borderRadius: BorderRadius.circular(99),
                child: Ink(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
