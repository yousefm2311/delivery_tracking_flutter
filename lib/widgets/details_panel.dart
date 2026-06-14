import 'dart:math' as math;

import 'package:delivery_tracking_flutter/constants/app_colors.dart';
import 'package:delivery_tracking_flutter/models/delivery_animation_state.dart';
import 'package:delivery_tracking_flutter/widgets/graphics/vertical_dotted_line_painter.dart';
import 'package:flutter/material.dart';

class DetailsPanel extends StatelessWidget {
  const DetailsPanel({
    super.key,
    required this.state,
    required this.onStepTapped,
  });

  final DeliveryAnimationState state;
  final ValueChanged<int> onStepTapped;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final panelHeight = math.min(
      screenHeight * 0.90,
      math.max(screenHeight * 0.58, 550.0),
    );

    return Container(
      height: panelHeight,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.panel],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 24,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned(
              left: -24,
              right: -24,
              top: 0,
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      AppColors.teal.withValues(alpha: 0.28),
                      AppColors.orange.withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                BookingHeader(status: state.statusLabel),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        StatusTimeline(
                          progress: state.timelineProgress,
                          activeStep: state.stageIndex,
                          onStepTapped: onStepTapped,
                        ),
                        const SizedBox(height: 20),
                        const OrderDetails(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // const CourierCard(),
                const SizedBox(height: 11),
                const BottomNavigation(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BookingHeader extends StatelessWidget {
  const BookingHeader({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final accent = statusAccent(status);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booking Id',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'H314315796',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Status',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Container(
                key: ValueKey(status),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      status,
                      style: const TextStyle(
                        color: AppColors.panel,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class StatusTimeline extends StatefulWidget {
  const StatusTimeline({
    super.key,
    required this.progress,
    required this.activeStep,
    required this.onStepTapped,
  });

  final double progress;
  final int activeStep;
  final ValueChanged<int> onStepTapped;

  @override
  State<StatusTimeline> createState() => _StatusTimelineState();
}

class _StatusTimelineState extends State<StatusTimeline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathController;

  @override
  void initState() {
    super.initState();
    // Looping reverse controller to simulate breathing glow on the active node
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = [
      Icons.check_rounded,
      Icons.inventory_2_rounded,
      Icons.local_shipping_rounded,
      Icons.warehouse_rounded,
      Icons.near_me_rounded,
      Icons.flag_rounded,
    ];
    final labels = [
      'Confirmed',
      'Packed',
      'Assigned',
      'Transit',
      'Arriving',
      'Delivered',
    ];
    final descriptions = [
      'Diriyah, Riyadh',
      'Riyadh Sorting Center',
      'Courier Assigned',
      'In Transit',
      'Jeddah Hub',
      'Jawhra, Jeddah',
    ];
    final times = [
      '10:00 AM',
      '02:30 PM',
      '04:00 PM',
      '11:15 PM',
      '08:45 AM',
      '10:00 AM',
    ];
    final dates = [
      '18 Oct 2026',
      '18 Oct 2026',
      '18 Oct 2026',
      '18 Oct 2026',
      '19 Oct 2026',
      '19 Oct 2026',
    ];

    const double rowHeight = 76.0;
    const double nodeWidth = 56.0;
    final int stepCount = icons.length;
    final double totalHeight = rowHeight * stepCount;
    final double firstNodeCenterY = rowHeight / 2;
    final double lastNodeCenterY = totalHeight - (rowHeight / 2);
    final double activePathLength = lastNodeCenterY - firstNodeCenterY;

    final smoothProgress = widget.progress.clamp(0.0, 1.0);
    // Calculate runner Y position matching the progress line
    final runnerY = firstNodeCenterY + (smoothProgress * activePathLength);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: SizedBox(
        height: totalHeight,
        child: Stack(
          children: [
            // Background Vertical Dotted Line
            Positioned(
              left: nodeWidth / 2 - 1, // center the line on nodeWidth / 2
              top: firstNodeCenterY,
              bottom: totalHeight - lastNodeCenterY,
              child: CustomPaint(
                size: Size(2, activePathLength),
                painter: VerticalDottedLinePainter(progress: smoothProgress),
              ),
            ),

            // Live sliding runner dot
            Positioned(
              left: (nodeWidth / 2) - 3.5, // Center the 7px dot
              top: runnerY - 3.5,          // Center the 7px dot vertically
              child: IgnorePointer(
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: 0.55),
                        blurRadius: 14,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Vertical list of steps
            AnimatedBuilder(
              animation: _breathController,
              builder: (context, child) {
                final breath = _breathController.value;
                return Column(
                  children: List.generate(stepCount, (index) {
                    final active = smoothProgress >= (index * 0.2) - 0.01;
                    final current = index == widget.activeStep;

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onStepTapped(index),
                      child: SizedBox(
                        height: rowHeight,
                        child: Row(
                          children: [
                            // Timeline circle node on the left side
                            SizedBox(
                              width: nodeWidth,
                              child: Center(
                                child: Transform.scale(
                                  scale: current ? (1.08 + breath * 0.08) : 1.0,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AppColors.orange
                                          : Colors.white.withValues(alpha: 0.08),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: active
                                            ? Colors.white.withValues(alpha: 0.16)
                                            : Colors.white.withValues(alpha: 0.05),
                                      ),
                                      boxShadow: active
                                          ? [
                                              BoxShadow(
                                                color: AppColors.orange.withValues(
                                                  alpha: current 
                                                      ? 0.35 + (breath * 0.25)
                                                      : 0.24,
                                                ),
                                                blurRadius: current 
                                                    ? 10 + (breath * 10)
                                                    : 14,
                                                spreadRadius: current 
                                                    ? 1 + (breath * 2.5)
                                                    : 1,
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Icon(
                                      icons[index],
                                      color: active ? Colors.white : AppColors.muted,
                                      size: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Details block to the right of the node
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 8.0, right: 4.0),
                                child: Row(
                                  children: [
                                    // Title and description
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            labels[index],
                                            style: TextStyle(
                                              color: active ? Colors.white : AppColors.muted,
                                              fontSize: 14,
                                              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            descriptions[index],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: active ? Colors.white70 : AppColors.muted.withValues(alpha: 0.8),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Date and time
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          times[index],
                                          style: TextStyle(
                                            color: active ? AppColors.orange : AppColors.muted,
                                            fontSize: 12,
                                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          dates[index],
                                          style: TextStyle(
                                            color: AppColors.muted.withValues(alpha: 0.8),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


class OrderDetails extends StatelessWidget {
  const OrderDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: MetricTile(
            icon: Icons.person_rounded,
            label: 'Customer',
            value: 'Ahmad Kawsar',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: MetricTile(
            icon: Icons.payments_rounded,
            label: 'Cost',
            value: r'$120.00',
          ),
        ),
        SizedBox(width: 10),
        SmallMetricTile(label: 'Qty', value: '1 Box'),
        SizedBox(width: 10),
        SmallMetricTile(label: 'Weight', value: '10 Kg'),
      ],
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.teal, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SmallMetricTile extends StatelessWidget {
  const SmallMetricTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 66,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class CourierCard extends StatelessWidget {
  const CourierCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFF303236),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_pin_rounded,
              color: Colors.white70,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DailyFlutterUI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Row(
                  children: [
                    PulsingDot(),
                    SizedBox(width: 5),
                    Text(
                      'On the way • ⭐ 4.9',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const CircleButton(icon: Icons.call_rounded, filled: true),
          const SizedBox(width: 10),
          const CircleButton(icon: Icons.chat_bubble_rounded, filled: false),
        ],
      ),
    );
  }
}

class PulsingDot extends StatefulWidget {
  const PulsingDot({super.key});

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final value = _pulseController.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 8 + (12 * value),
              height: 8 + (12 * value),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal.withValues(alpha: (1.0 - value) * 0.7),
              ),
            ),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal,
              ),
            ),
          ],
        );
      },
    );
  }
}

class CircleButton extends StatelessWidget {
  const CircleButton({super.key, required this.icon, required this.filled});

  final IconData icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: filled ? AppColors.orange : Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: filled ? Colors.white : AppColors.panel,
        size: 20,
      ),
    );
  }
}

class BottomNavigation extends StatelessWidget {
  const BottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          NavItem(icon: Icons.home_rounded, label: 'Home'),
          NavItem(icon: Icons.receipt_long_rounded, label: 'Shipment'),
          AddNavButton(),
          NavItem(
            icon: Icons.near_me_rounded,
            label: 'Tracking',
            active: true,
          ),
          NavItem(icon: Icons.person_rounded, label: 'Profile'),
        ],
      ),
    );
  }
}

class NavItem extends StatelessWidget {
  const NavItem({
    super.key,
    required this.icon,
    required this.label,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.orange : AppColors.muted;
    return SizedBox(
      width: 58,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class AddNavButton extends StatelessWidget {
  const AddNavButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.orange,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
    );
  }
}
