import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: _AppColors.panel,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DeliveryTrackingApp());
}

class DeliveryTrackingApp extends StatelessWidget {
  const DeliveryTrackingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Delivery Tracking',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: _AppColors.panel,
      ),
      home: const TrackingScreen(),
    );
  }
}

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.panel,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final state = _DeliveryAnimationState.from(_controller.value);
          return Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    Expanded(flex: 47, child: _HeroTrackingArea(state: state)),
                    const Expanded(flex: 53, child: SizedBox()),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _DetailsPanel(state: state),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroTrackingArea extends StatelessWidget {
  const _HeroTrackingArea({required this.state});

  final _DeliveryAnimationState state;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _HeroBackgroundPainter()),
          AnimatedOpacity(
            opacity: state.mapOpacity,
            duration: const Duration(milliseconds: 120),
            child: Transform.scale(
              scale: state.mapScale,
              alignment: const Alignment(0.72, -0.72),
              child: CustomPaint(
                painter: _MapPainter(
                  progress: state.routeProgress,
                  arrivalGlow: state.arrivalGlow,
                ),
              ),
            ),
          ),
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
                    child: _ParcelGraphic(),
                  ),
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: state.confirmedOpacity,
            duration: const Duration(milliseconds: 100),
            child: Center(
              child: SizedBox(
                width: 210,
                height: 160,
                child: _StampedParcelGraphic(
                  stampLabel: 'CONFIRMED',
                  progress: state.confirmedStampProgress,
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: state.packedOpacity,
            duration: const Duration(milliseconds: 100),
            child: Center(
              child: SizedBox(
                width: double.infinity,
                height: 230,
                child: _PackedScannerGraphic(
                  progress: state.packedMoveProgress,
                  scannerPulse: state.scannerPulse,
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: state.deliveredOpacity,
            duration: const Duration(milliseconds: 120),
            child: Center(
              child: SizedBox(
                width: 210,
                height: 160,
                child: _StampedParcelGraphic(
                  stampLabel: 'DELIVERED',
                  progress: state.deliveredStampProgress,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({required this.state});

  final _DeliveryAnimationState state;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final panelHeight = math.min(
      screenHeight * 0.90,
      math.max(screenHeight * 0.54, 510.0),
    );

    return Container(
      height: panelHeight,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
      decoration: BoxDecoration(
        color: _AppColors.panel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_AppColors.surface, _AppColors.panel],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, -8),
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
                      _AppColors.teal.withValues(alpha: 0.28),
                      _AppColors.orange.withValues(alpha: 0.22),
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
                _BookingHeader(status: state.statusLabel),
                const SizedBox(height: 16),
                _StatusTimeline(
                  progress: state.timelineProgress,
                  activeStep: state.stageIndex,
                ),
                const SizedBox(height: 14),
                const _RouteDates(),
                const SizedBox(height: 14),
                const _OrderDetails(),
                const Spacer(),
                // const _CourierCard(),
                const SizedBox(height: 11),
                const _BottomNavigation(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingHeader extends StatelessWidget {
  const _BookingHeader({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final accent = _statusAccent(status);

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
                  color: _AppColors.muted,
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
                color: _AppColors.muted,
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
                        color: _AppColors.panel,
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

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.progress, required this.activeStep});

  final double progress;
  final int activeStep;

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

    return Container(
      height: 72,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: _AppColors.surfaceSoft.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final railWidth = constraints.maxWidth - 28;
          final runnerX = 14 + railWidth * progress.clamp(0.0, 1.0);

          return Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 14,
                right: 14,
                top: 15,
                child: CustomPaint(
                  size: Size(railWidth, 2),
                  painter: _DottedLinePainter(progress: progress),
                ),
              ),
              Positioned(
                left: runnerX - 4,
                top: 10,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _AppColors.orange,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _AppColors.orange.withValues(alpha: 0.55),
                        blurRadius: 14,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(icons.length, (index) {
                  final active = index <= activeStep;
                  final current = index == activeStep;
                  return SizedBox(
                    width: 52,
                    child: Column(
                      children: [
                        Transform.scale(
                          scale: current ? 1.10 : 1.0,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: active
                                  ? _AppColors.orange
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
                                        color: _AppColors.orange.withValues(
                                          alpha: current ? 0.50 : 0.24,
                                        ),
                                        blurRadius: 14,
                                        spreadRadius: 1,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              icons[index],
                              color: active ? Colors.white : _AppColors.muted,
                              size: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          style: TextStyle(
                            color: active ? Colors.white : _AppColors.muted,
                            fontSize: 7,
                            fontWeight: active
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RouteDates extends StatelessWidget {
  const _RouteDates();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _AppColors.surfaceSoft.withValues(alpha: 0.52),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: _DateBlock(
              label: 'Created, 18 Oct 2026',
              value: 'Diriyah, Riyadh',
            ),
          ),
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: _AppColors.teal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: _AppColors.teal,
              size: 20,
            ),
          ),
          const Expanded(
            child: _DateBlock(
              label: 'Estimated, 19 Oct 2026',
              value: 'Jawhra, Jeddah',
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _OrderDetails extends StatelessWidget {
  const _OrderDetails();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _MetricTile(
            icon: Icons.person_rounded,
            label: 'Customer',
            value: 'Ahmad Kawsar',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _MetricTile(
            icon: Icons.payments_rounded,
            label: 'Cost',
            value: r'$120.00',
          ),
        ),
        SizedBox(width: 10),
        _SmallMetricTile(label: 'Qty', value: '1 Box'),
        SizedBox(width: 10),
        _SmallMetricTile(label: 'Weight', value: '10 Kg'),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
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
        color: _AppColors.surfaceSoft.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: _AppColors.teal, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _AppColors.muted,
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

class _SmallMetricTile extends StatelessWidget {
  const _SmallMetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 66,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _AppColors.surfaceSoft.withValues(alpha: 0.48),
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
              color: _AppColors.muted,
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

// class _CourierCard extends StatelessWidget {
//   const _CourierCard();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 58,
//       padding: const EdgeInsets.symmetric(horizontal: 14),
//       decoration: BoxDecoration(
//         color: _AppColors.surfaceSoft.withValues(alpha: 0.72),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 38,
//             height: 38,
//             decoration: const BoxDecoration(
//               color: Color(0xFF303236),
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(
//               Icons.person_pin_rounded,
//               color: Colors.white70,
//               size: 24,
//             ),
//           ),
//           const SizedBox(width: 12),
//           const Expanded(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'DailyFlutterUI',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 15,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//                 SizedBox(height: 3),
//                 Text(
//                   'Courier',
//                   style: TextStyle(
//                     color: _AppColors.muted,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const _CircleButton(icon: Icons.call_rounded, filled: true),
//           const SizedBox(width: 10),
//           const _CircleButton(icon: Icons.chat_bubble_rounded, filled: false),
//         ],
//       ),
//     );
//   }
// }

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: _AppColors.surfaceSoft.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavItem(icon: Icons.home_rounded, label: 'Home'),
          _NavItem(icon: Icons.receipt_long_rounded, label: 'Shipment'),
          _AddNavButton(),
          _NavItem(
            icon: Icons.near_me_rounded,
            label: 'Tracking',
            active: true,
          ),
          _NavItem(icon: Icons.person_rounded, label: 'Profile'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? _AppColors.orange : _AppColors.muted;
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

class _AddNavButton extends StatelessWidget {
  const _AddNavButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: _AppColors.orange,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _AppColors.orange.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
    );
  }
}

// class _CircleButton extends StatelessWidget {
//   const _CircleButton({required this.icon, required this.filled});

//   final IconData icon;
//   final bool filled;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 42,
//       height: 42,
//       decoration: BoxDecoration(
//         color: filled ? _AppColors.orange : Colors.white,
//         shape: BoxShape.circle,
//       ),
//       child: Icon(
//         icon,
//         color: filled ? Colors.white : _AppColors.panel,
//         size: 20,
//       ),
//     );
//   }
// }

class _StampedParcelGraphic extends StatelessWidget {
  const _StampedParcelGraphic({
    required this.stampLabel,
    required this.progress,
  });

  final String stampLabel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final safeProgress = progress.clamp(0.0, 1.0);
    final drop = Curves.easeOutBack.transform(safeProgress);
    final parcelSettle = Curves.easeOut.transform(safeProgress);

    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(0, 9 - parcelSettle * 7),
          child: const SizedBox(
            width: 152,
            height: 136,
            child: _ParcelGraphic(),
          ),
        ),
        Opacity(
          opacity: safeProgress,
          child: Transform.translate(
            offset: Offset(0, -76 + 76 * drop),
            child: Transform.rotate(
              angle: -0.16 + (1 - drop) * 0.22,
              child: SizedBox(
                width: 168,
                height: 62,
                child: _StampGraphic(label: stampLabel),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StampGraphic extends StatelessWidget {
  const _StampGraphic({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _StampPainter(label: label));
  }
}

class _HeroBackgroundPainter extends CustomPainter {
  const _HeroBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF7FAFB), Color(0xFFEAF1F3)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final tealWash = Paint()
      ..color = _AppColors.teal.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32);
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.68),
      92,
      tealWash,
    );

    final amberWash = Paint()
      ..color = _AppColors.orange.withValues(alpha: 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36);
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.22),
      86,
      amberWash,
    );

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.62)
      ..strokeWidth = 2;
    for (var x = -40.0; x < size.width + 40; x += 84) {
      canvas.drawLine(Offset(x, 0), Offset(x + 70, size.height), gridPaint);
    }
    for (var y = 52.0; y < size.height; y += 72) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeroBackgroundPainter oldDelegate) => false;
}

class _ParcelGraphic extends StatelessWidget {
  const _ParcelGraphic();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _ParcelPainter());
  }
}

class _PackedScannerGraphic extends StatelessWidget {
  const _PackedScannerGraphic({
    required this.progress,
    required this.scannerPulse,
  });

  final double progress;
  final double scannerPulse;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PackedScannerPainter(
        progress: progress,
        scannerPulse: scannerPulse,
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.progress, required this.arrivalGlow});

  final double progress;
  final double arrivalGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFF1F4F6);
    canvas.drawRect(Offset.zero & size, background);

    final blockPaint = Paint()..color = const Color(0xFFE0E6EA);
    final paleOrange = Paint()
      ..color = _AppColors.orange.withValues(alpha: 0.07);
    final paleGreen = Paint()
      ..color = const Color(0xFF78C59A).withValues(alpha: 0.12);

    final blocks = [
      Rect.fromLTWH(size.width * 0.08, size.height * 0.22, 72, 58),
      Rect.fromLTWH(size.width * 0.36, size.height * 0.16, 58, 34),
      Rect.fromLTWH(size.width * 0.55, size.height * 0.23, 96, 48),
      Rect.fromLTWH(size.width * 0.18, size.height * 0.46, 78, 48),
      Rect.fromLTWH(size.width * 0.48, size.height * 0.54, 72, 38),
      Rect.fromLTWH(size.width * 0.68, size.height * 0.42, 86, 55),
      Rect.fromLTWH(size.width * 0.29, size.height * 0.69, 110, 46),
      Rect.fromLTWH(size.width * 0.73, size.height * 0.70, 68, 44),
    ];
    for (var i = 0; i < blocks.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(blocks[i], const Radius.circular(4)),
        i.isEven ? blockPaint : paleOrange,
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-20, size.height * 0.55, 130, 90),
        const Radius.circular(8),
      ),
      paleGreen,
    );

    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    for (final x in [0.18, 0.38, 0.58, 0.78]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * x, size.height),
        roadPaint,
      );
    }
    for (final y in [0.26, 0.46, 0.66, 0.84]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * y),
        roadPaint,
      );
    }
    canvas.drawLine(
      Offset(-20, size.height * 0.86),
      Offset(size.width * 0.28, -20),
      roadPaint..strokeWidth = 11,
    );

    final route = Path()
      ..moveTo(size.width * 0.07, size.height * 0.73)
      ..cubicTo(
        size.width * 0.20,
        size.height * 0.63,
        size.width * 0.18,
        size.height * 0.49,
        size.width * 0.33,
        size.height * 0.42,
      )
      ..cubicTo(
        size.width * 0.48,
        size.height * 0.33,
        size.width * 0.55,
        size.height * 0.47,
        size.width * 0.66,
        size.height * 0.27,
      )
      ..cubicTo(
        size.width * 0.75,
        size.height * 0.10,
        size.width * 0.84,
        size.height * 0.18,
        size.width * 0.86,
        size.height * 0.08,
      );

    final metric = route.computeMetrics().first;
    final partialRoute = metric.extractPath(0, metric.length * progress);
    final routePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(partialRoute, routePaint);

    final start = Offset(size.width * 0.07, size.height * 0.73);
    _drawMapPin(canvas, start, Colors.black, Icons.home_rounded);

    if (progress > 0.05) {
      final tangent = metric.getTangentForOffset(metric.length * progress);
      if (tangent != null) {
        if (arrivalGlow > 0) {
          final glowPaint = Paint()
            ..color = _AppColors.orange.withValues(alpha: 0.22 * arrivalGlow);
          canvas.drawCircle(tangent.position, 26 + 10 * arrivalGlow, glowPaint);
          canvas.drawCircle(
            tangent.position,
            42 + 18 * arrivalGlow,
            glowPaint
              ..color = _AppColors.orange.withValues(alpha: 0.08 * arrivalGlow),
          );
        }
        _drawMapPin(
          canvas,
          tangent.position,
          _AppColors.orange,
          Icons.location_on,
        );
      }
    }
  }

  void _drawMapPin(Canvas canvas, Offset center, Color color, IconData icon) {
    final paint = Paint()..color = color;
    canvas.drawCircle(center, 17, paint);
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
          fontSize: 16,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arrivalGlow != arrivalGlow;
  }
}

class _PackedScannerPainter extends CustomPainter {
  _PackedScannerPainter({required this.progress, required this.scannerPulse});

  final double progress;
  final double scannerPulse;

  @override
  void paint(Canvas canvas, Size size) {
    final beltRect = Rect.fromLTWH(24, size.height * 0.70, size.width - 48, 28);
    final beltPaint = Paint()..color = const Color(0xFF3A3B3F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(beltRect, const Radius.circular(14)),
      beltPaint,
    );

    final arrowPainter = TextPainter(textDirection: TextDirection.ltr);
    final beltShift = (progress * 26) % 31;
    for (
      var x = beltRect.left + 18 - beltShift;
      x < beltRect.right - 10;
      x += 31
    ) {
      arrowPainter.text = TextSpan(
        text: String.fromCharCode(Icons.chevron_right_rounded.codePoint),
        style: TextStyle(
          fontFamily: Icons.chevron_right_rounded.fontFamily,
          package: Icons.chevron_right_rounded.fontPackage,
          color: Colors.white.withValues(alpha: 0.25),
          fontSize: 19,
        ),
      );
      arrowPainter.layout();
      arrowPainter.paint(canvas, Offset(x, beltRect.top + 4));
    }

    final borderPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(beltRect, const Radius.circular(14)),
      borderPaint,
    );

    final scannerX = size.width / 2;
    final parcelX = _lerp(
      size.width * 0.23,
      size.width * 0.77,
      Curves.easeInOut.transform(progress),
    );
    final parcelY = size.height * 0.50 + math.sin(progress * math.pi * 2) * 4;
    final scanStrength =
        (1 - ((parcelX - scannerX).abs() / (size.width * 0.24))).clamp(
          0.0,
          1.0,
        );
    final beamAlpha = 0.10 + scannerPulse * 0.10 + scanStrength * 0.22;
    final center = Offset(scannerX, size.height * 0.46);
    final beamPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _AppColors.orange.withValues(alpha: beamAlpha),
              _AppColors.orange.withValues(alpha: beamAlpha * 0.16),
            ],
          ).createShader(
            Rect.fromCenter(
              center: center,
              width: 70,
              height: size.height * 0.58,
            ),
          );
    final beam = Path()
      ..moveTo(center.dx - 30, 0)
      ..lineTo(center.dx + 30, 0)
      ..lineTo(center.dx + 52, size.height * 0.60)
      ..lineTo(center.dx - 52, size.height * 0.60)
      ..close();
    canvas.drawPath(beam, beamPaint);

    const parcel = _ParcelPainter();
    canvas.save();
    canvas.translate(parcelX - 69, parcelY - 65);
    parcel.paint(canvas, const Size(138, 130));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PackedScannerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.scannerPulse != scannerPulse;
  }
}

class _StampPainter extends CustomPainter {
  _StampPainter({required this.label});

  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final stampRect = Rect.fromLTWH(5, 8, size.width - 10, size.height - 16);
    final stampPaint = Paint()
      ..color = _AppColors.orange.withValues(alpha: 0.68)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(stampRect, const Radius.circular(3)),
      stampPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(stampRect.deflate(6), const Radius.circular(2)),
      stampPaint..strokeWidth = 1.4,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Color(0xCCF47B20),
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: stampRect.width - 12);
    textPainter.paint(
      canvas,
      Offset(
        stampRect.center.dx - textPainter.width / 2,
        stampRect.center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _StampPainter oldDelegate) {
    return oldDelegate.label != label;
  }
}

class _ParcelPainter extends CustomPainter {
  const _ParcelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.31),
        width: size.width * 0.56,
        height: 15,
      ),
      shadowPaint,
    );

    final frontPaint = Paint()..color = const Color(0xFFC88D3F);
    final sidePaint = Paint()..color = const Color(0xFFAA6F2C);
    final topPaint = Paint()..color = const Color(0xFFE0B06B);
    final tapePaint = Paint()..color = const Color(0xFFF4D8A4);
    final edgePaint = Paint()
      ..color = const Color(0xFF8F5A25).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final front = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx - 5, center.dy + 9),
        width: size.width * 0.37,
        height: size.height * 0.42,
      ),
      const Radius.circular(4),
    );
    final side = Path()
      ..moveTo(front.right, front.top + 4)
      ..lineTo(front.right + size.width * 0.16, front.top - size.height * 0.08)
      ..lineTo(
        front.right + size.width * 0.16,
        front.bottom - size.height * 0.08,
      )
      ..lineTo(front.right, front.bottom - 2)
      ..close();
    final top = Path()
      ..moveTo(front.left + 2, front.top)
      ..lineTo(front.right, front.top + 4)
      ..lineTo(front.right + size.width * 0.16, front.top - size.height * 0.08)
      ..lineTo(front.left + size.width * 0.17, front.top - size.height * 0.10)
      ..close();

    canvas.drawPath(side, sidePaint);
    canvas.drawPath(top, topPaint);
    canvas.drawRRect(front, frontPaint);
    canvas.drawPath(side, edgePaint);
    canvas.drawPath(top, edgePaint);
    canvas.drawRRect(front, edgePaint);

    final tapeX = front.left + front.width * 0.47;
    canvas.drawRect(
      Rect.fromLTWH(tapeX, front.top + 2, front.width * 0.18, front.height - 4),
      tapePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(tapeX + front.width * 0.18, front.top + 2)
        ..lineTo(
          tapeX + front.width * 0.18 + size.width * 0.13,
          front.top - size.height * 0.07,
        )
        ..lineTo(
          tapeX + front.width * 0.18 + size.width * 0.13,
          front.top + size.height * 0.08,
        )
        ..lineTo(tapeX + front.width * 0.18, front.top + size.height * 0.16)
        ..close(),
      tapePaint..color = const Color(0xFFECC789),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          front.left + 8,
          front.top + 10,
          front.width * 0.26,
          front.height * 0.22,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF1D7A3),
    );
  }

  @override
  bool shouldRepaint(covariant _ParcelPainter oldDelegate) => false;
}

class _DottedLinePainter extends CustomPainter {
  _DottedLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final inactivePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.17)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final activePaint = Paint()
      ..color = _AppColors.orange
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    var x = 0.0;
    while (x < size.width) {
      final end = math.min(x + 2, size.width);
      canvas.drawLine(Offset(x, 0), Offset(end, 0), inactivePaint);
      if (x <= size.width * progress) {
        canvas.drawLine(Offset(x, 0), Offset(end, 0), activePaint);
      }
      x += 7;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _DeliveryAnimationState {
  const _DeliveryAnimationState({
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

  factory _DeliveryAnimationState.from(double value) {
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

    return _DeliveryAnimationState(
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

class _AppColors {
  static const panel = Color(0xFF101419);
  static const surface = Color(0xFF171D24);
  static const surfaceSoft = Color(0xFF202832);
  static const orange = Color(0xFFFF8A3D);
  static const teal = Color(0xFF35D0BA);
  static const muted = Color(0xFF8A929D);
}

double _lerp(double begin, double end, double progress) {
  return begin + (end - begin) * progress;
}

Color _statusAccent(String status) {
  return switch (status) {
    'Transit' || 'Arriving' || 'Delivered' => _AppColors.teal,
    _ => _AppColors.orange,
  };
}
