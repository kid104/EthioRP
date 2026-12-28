import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ethiorp_logo_text.dart';

class TrustHubSection extends StatefulWidget {
  final bool isDesktop;
  const TrustHubSection({super.key, required this.isDesktop});

  @override
  State<TrustHubSection> createState() => _TrustHubSectionState();
}

class _TrustHubSectionState extends State<TrustHubSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Random _random = Random();
  Timer? _pauseTimer;

  // In-scope modules aligned strictly with the thesis proposal
  static const List<String> _leftModules = [
    'Inventory\nManagement',
    'Sales\nRecording',
    'Purchasing',
    'Customers &\nSuppliers',
  ];

  static const List<String> _rightModules = [
    'Basic Employee\nRecords',
    'User & Access\n(RBAC)',
    'Basic\nReporting',
    'AI-Assisted\nFeature',
  ];

  int _activeIndex = 0; // 0..7 across left + right
  bool _isOutbound = true; // true: center -> module, false: module -> center

  // Colors for the traveling beam (EthioRP green, yellow, red + crisp blue)
  static const List<List<Color>> _beamPalettes = [
    [AppTheme.ethioGreen, AppTheme.ethioYellow, AppTheme.ethioRed],
    [AppTheme.primaryBlue, AppTheme.infoSkyLight, AppTheme.indigo],
    [AppTheme.ethioGreen, AppTheme.infoSkyLight, AppTheme.primaryBlue],
    [AppTheme.ethioRed, AppTheme.ethioYellow, AppTheme.primaryBlue],
  ];

  int _paletteIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(
            milliseconds: 2200,
          ), // Slower, smoother travel
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            // Wait briefly after the beam disappears inside the target
            _pauseTimer?.cancel();
            _pauseTimer = Timer(const Duration(milliseconds: 450), () {
              if (!mounted) return;
              setState(() {
                if (_isOutbound) {
                  // Bounce back from the same module to center
                  _isOutbound = false;
                } else {
                  // Pick a random new module and beam color
                  _isOutbound = true;
                  final total = _leftModules.length + _rightModules.length;
                  int next = _random.nextInt(total);
                  if (next == _activeIndex) next = (next + 1) % total;
                  _activeIndex = next;
                  _paletteIndex = _random.nextInt(_beamPalettes.length);
                }
              });
              _controller.forward(from: 0.0);
            });
          }
        });

    _controller.forward();
  }

  @override
  void dispose() {
    _pauseTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.bgTint,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isDesktop ? 64 : 20,
        vertical: 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            children: [
              Text(
                'EthioRP you can trust and grow with',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: widget.isDesktop ? 34 : 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  'Built with a clean three-layer architecture—Flutter, Spring Boot, and MySQL—EthioRP connects core Ethiopian SME workflows in one reliable, lightweight platform designed for simplicity and growth.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppTheme.textMuted,
                    height: 1.55,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              widget.isDesktop ? _buildDesktopHub() : _buildMobileHub(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopHub() {
    const double diagramHeight = 360;

    return SizedBox(
      height: diagramHeight,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated curved lines & traveling beam
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) {
                  return CustomPaint(
                    painter: _HubBeamPainter(
                      leftCount: _leftModules.length,
                      rightCount: _rightModules.length,
                      activeIndex: _activeIndex,
                      progress: _controller.value,
                      isOutbound: _isOutbound,
                      beamColors: _beamPalettes[_paletteIndex],
                    ),
                  );
                },
              ),
            ),
          ),

          // Left Module Nodes
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_leftModules.length, (i) {
                return _moduleCard(
                  label: _leftModules[i],
                  isActive: _activeIndex == i,
                );
              }),
            ),
          ),

          // Center EthioRP Hub
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderLight),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.textDark.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const EthioRpLogoText(fontSize: 24),
          ),

          // Right Module Nodes
          Align(
            alignment: Alignment.centerRight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_rightModules.length, (i) {
                final globalIndex = _leftModules.length + i;
                return _moduleCard(
                  label: _rightModules[i],
                  isActive: _activeIndex == globalIndex,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHub() {
    final allModules = [..._leftModules, ..._rightModules];
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: AppTheme.textDark.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const EthioRpLogoText(fontSize: 24),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: List.generate(allModules.length, (i) {
            return _moduleCard(
              label: allModules[i].replaceAll('\n', ' '),
              isActive: _activeIndex == i,
              width: 165,
            );
          }),
        ),
      ],
    );
  }

  Widget _moduleCard({
    required String label,
    required bool isActive,
    double width = 160,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? AppTheme.primaryBlue : AppTheme.borderLight,
          width: isActive ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? AppTheme.primaryBlue.withValues(alpha: 0.14)
                : AppTheme.textDark.withValues(alpha: 0.04),
            blurRadius: isActive ? 18 : 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.textDark,
          height: 1.25,
        ),
      ),
    );
  }
}

class _HubBeamPainter extends CustomPainter {
  final int leftCount;
  final int rightCount;
  final int activeIndex;
  final double progress;
  final bool isOutbound;
  final List<Color> beamColors;

  _HubBeamPainter({
    required this.leftCount,
    required this.rightCount,
    required this.activeIndex,
    required this.progress,
    required this.isOutbound,
    required this.beamColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const double nodeHalfWidth = 160;
    const double hubHalfWidth = 72;

    final basePaint = Paint()
      ..color = AppTheme.borderStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final List<Path> allPaths = [];

    // Left paths (center -> left module)
    for (int i = 0; i < leftCount; i++) {
      final y = _nodeCenterY(i, leftCount, size.height);
      final start = Offset(center.dx - hubHalfWidth, center.dy);
      final end = Offset(nodeHalfWidth, y);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          (start.dx + end.dx) / 2,
          start.dy,
          (start.dx + end.dx) / 2,
          end.dy,
          end.dx,
          end.dy,
        );
      allPaths.add(path);
      canvas.drawPath(path, basePaint);
    }

    // Right paths (center -> right module)
    for (int i = 0; i < rightCount; i++) {
      final y = _nodeCenterY(i, rightCount, size.height);
      final start = Offset(center.dx + hubHalfWidth, center.dy);
      final end = Offset(size.width - nodeHalfWidth, y);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          (start.dx + end.dx) / 2,
          start.dy,
          (start.dx + end.dx) / 2,
          end.dy,
          end.dx,
          end.dy,
        );
      allPaths.add(path);
      canvas.drawPath(path, basePaint);
    }

    // Draw the colorful animated beam so it emerges from and disappears into each box
    if (activeIndex < allPaths.length) {
      final activePath = allPaths[activeIndex];
      final metrics = activePath.computeMetrics().toList();
      if (metrics.isEmpty) return;

      final metric = metrics.first;
      final totalLen = metric.length;
      final beamLen = totalLen * 0.28;

      // Travel range covers full line PLUS one full beamLen so the tail fully enters the target
      final travelRange = totalLen + beamLen;
      final double startDist;
      final double endDist;

      if (isOutbound) {
        final head = progress * travelRange;
        startDist = (head - beamLen).clamp(0.0, totalLen);
        endDist = head.clamp(0.0, totalLen);
      } else {
        final head = totalLen - (progress * travelRange);
        startDist = head.clamp(0.0, totalLen);
        endDist = (head + beamLen).clamp(0.0, totalLen);
      }

      if (endDist > startDist) {
        final beamSegment = metric.extractPath(startDist, endDist);
        final bounds = beamSegment.getBounds();

        final beamPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(colors: beamColors).createShader(bounds);

        final glowPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round
          ..color = beamColors.first.withValues(alpha: 0.28);

        canvas.drawPath(beamSegment, glowPaint);
        canvas.drawPath(beamSegment, beamPaint);
      }
    }
  }

  double _nodeCenterY(int index, int count, double height) {
    if (count == 1) return height / 2;
    const double cardHalfHeight = 28;
    final usableHeight = height - (cardHalfHeight * 2);
    return cardHalfHeight + (usableHeight * index / (count - 1));
  }

  @override
  bool shouldRepaint(covariant _HubBeamPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.isOutbound != isOutbound;
  }
}
