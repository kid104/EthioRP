import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class BusinessCompanionSection extends StatelessWidget {
  final bool isDesktop;
  const BusinessCompanionSection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Your Smart Business\nCompanion',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: const Text(
            'EthioRP is a lightweight ERP prototype designed for small and medium-sized businesses in Ethiopia. It brings together inventory, sales, purchasing, customer and supplier records, basic employee records, and reporting in one simple, affordable system.',
            style: TextStyle(
              fontSize: 14.5,
              color: AppTheme.textMuted,
              height: 1.65,
            ),
          ),
        ),
      ],
    );

    final mockupCard = _buildWindowMockup();

    return Container(
      width: double.infinity,
      color: AppTheme.bgTint,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: textBlock),
                    const SizedBox(width: 48),
                    Expanded(flex: 6, child: mockupCard),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [textBlock, const SizedBox(height: 36), mockupCard],
                ),
        ),
      ),
    );
  }

  Widget _buildWindowMockup() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Outer soft container matching the screenshot frame
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(left: 20),
          padding: const EdgeInsets.fromLTRB(28, 22, 24, 28),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // macOS-style window dots
              const Row(
                children: [
                  _WindowDot(color: Color(0xFFFF5F56)),
                  SizedBox(width: 8),
                  _WindowDot(color: Color(0xFFFFBD2E)),
                  SizedBox(width: 8),
                  _WindowDot(color: Color(0xFF27C93F)),
                ],
              ),
              const SizedBox(height: 28),

              // Top feature item
              _featureRow(
                icon: Icons.inventory_2_outlined,
                title: 'Digital Inventory',
                subtitle: 'Track stock levels and movements in real time.',
              ),

              // Spacer reserved for the floating highlighted middle card
              const SizedBox(height: 112),

              // Bottom feature item
              _featureRow(
                icon: Icons.devices_rounded,
                title: 'Works on Any Device',
                subtitle: 'Run smoothly across phone, tablet, and desktop.',
              ),
            ],
          ),
        ),

        // Floating highlighted blue middle card (popping out to the left)
        Positioned(
          top: 132,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.30),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    color: AppTheme.primaryBlue,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 18),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Basic Reporting',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'View clear sales, stock, and purchasing summaries.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFDBEAFE),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _featureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppTheme.primaryBlue,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WindowDot extends StatelessWidget {
  final Color color;
  const _WindowDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
