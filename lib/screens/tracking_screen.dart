import 'package:flutter/material.dart';
import 'package:delivery_tracking_flutter/constants/app_colors.dart';
import 'package:delivery_tracking_flutter/models/delivery_animation_state.dart';
import 'package:delivery_tracking_flutter/widgets/hero_tracking_area.dart';
import 'package:delivery_tracking_flutter/widgets/details_panel.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 12800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        // If we are at the end, restart or resume
        if (_controller.value >= 1.0) {
          _controller.forward(from: 0.0).then((_) {
            if (_isPlaying) _controller.repeat();
          });
        } else {
          _controller.repeat();
        }
      } else {
        _controller.stop();
      }
    });
  }

  void _navigateToStep(int stepIndex) {
    // Map each status to an optimal time fraction in the 12.8s loop
    const stageValues = [0.18, 0.35, 0.48, 0.60, 0.78, 0.90];
    final target = stageValues[stepIndex];

    setState(() {
      _isPlaying = false;
      _controller.stop();
    });

    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.panel,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final state = DeliveryAnimationState.from(_controller.value);
          return Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    Expanded(
                      flex: 47,
                      child: HeroTrackingArea(
                        state: state,
                        isPlaying: _isPlaying,
                        onPlayPauseToggle: _togglePlayPause,
                      ),
                    ),
                    const Expanded(flex: 53, child: SizedBox()),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: DetailsPanel(
                  state: state,
                  onStepTapped: _navigateToStep,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
