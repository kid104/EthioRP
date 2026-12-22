import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ethiorp_logo_text.dart';

class DashboardMockup extends StatelessWidget {
  final bool isDesktop;
  const DashboardMockup({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.08),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop) _buildSidebar(),
          Expanded(
            child: Container(
              color: const Color(0xFFF8FAFC),
              child: Column(
                children: [
                  _buildTopBar(),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _buildKpiRow(isDesktop),
                        const SizedBox(height: 14),
                        _buildMiddleRow(isDesktop),
                        const SizedBox(height: 14),
                        _buildBottomRow(isDesktop),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SIDEBAR
  Widget _buildSidebar() {
    final modules = [
      (Icons.insights_outlined, 'Business Intelligence'),
      (Icons.account_balance_wallet_outlined, 'Accounts'),
      (Icons.inventory_2_outlined, 'Inventory'),
      (Icons.request_quote_outlined, 'Sales Quotation'),
      (Icons.help_outline_rounded, 'Enquiry'),
      (Icons.person_search_outlined, 'Lead'),
      (Icons.shopping_bag_outlined, 'Purchase Order'),
      (Icons.assignment_outlined, 'Material Requisition'),
      (Icons.local_shipping_outlined, 'Dispatch'),
      (Icons.precision_manufacturing_outlined, 'Production'),
      (Icons.groups_outlined, 'Buyers & Suppliers'),
      (Icons.bar_chart_outlined, 'Reports'),
      (Icons.event_outlined, 'Meetings'),
    ];

    return Container(
      width: 215,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: AppTheme.borderLight)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: EthioRpLogoText(fontSize: 19),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  size: 16,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Active Dashboard Item
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.grid_view_rounded, size: 16, color: Colors.white),
                SizedBox(width: 10),
                Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              'YOUR MODULES',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 4),
          ...modules.map(
            (m) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6.5),
              child: Row(
                children: [
                  Icon(m.$1, size: 15, color: const Color(0xFF64748B)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m.$2,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF334155),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TOP SEARCH BAR
  Widget _buildTopBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 17, color: AppTheme.textMuted),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Search (Ctrl+/)',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
            ),
          ),
          const Icon(
            Icons.translate_rounded,
            size: 16,
            color: Color(0xFF475569),
          ),
          const SizedBox(width: 12),
          const Icon(
            Icons.grid_view_outlined,
            size: 16,
            color: Color(0xFF475569),
          ),
          const SizedBox(width: 12),
          const Icon(
            Icons.light_mode_outlined,
            size: 16,
            color: Color(0xFF475569),
          ),
          const SizedBox(width: 12),
          const Icon(
            Icons.notifications_none_rounded,
            size: 17,
            color: Color(0xFF475569),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 13,
            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
            child: const Text(
              'KT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // KPI CARDS ROW
  Widget _buildKpiRow(bool isDesktop) {
    final kpis = [
      (
        'Revenue',
        'ETB 896,456',
        Icons.account_balance_wallet_outlined,
        const Color(0xFF0EA5E9),
      ),
      (
        'Sales Orders',
        '10,962',
        Icons.shopping_cart_outlined,
        const Color(0xFF2563EB),
      ),
      (
        'Pending Invoices',
        '956',
        Icons.receipt_long_outlined,
        const Color(0xFFF59E0B),
      ),
      (
        'Pending Deliveries',
        '789',
        Icons.local_shipping_outlined,
        const Color(0xFF10B981),
      ),
      (
        'Inventory Items',
        '6.4K',
        Icons.inventory_2_outlined,
        const Color(0xFF6366F1),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kpis.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 5 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 92,
      ),
      itemBuilder: (_, i) {
        final k = kpis[i];
        return Container(
          padding: const EdgeInsets.all(13),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: k.$4.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(k.$3, size: 15, color: k.$4),
                  ),
                  const Icon(
                    Icons.more_vert_rounded,
                    size: 15,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    k.$1,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppTheme.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    k.$2,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // MIDDLE ROW (Total Revenue + Growth Gauge | Income Area Chart)
  Widget _buildMiddleRow(bool isDesktop) {
    final revenueCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: isDesktop
          ? Row(
              children: [
                Expanded(flex: 6, child: _buildRevenueBars()),
                Container(
                  width: 1,
                  height: 170,
                  color: AppTheme.borderLight,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                Expanded(flex: 4, child: _buildGrowthGauge()),
              ],
            )
          : Column(
              children: [
                _buildRevenueBars(),
                const SizedBox(height: 16),
                _buildGrowthGauge(),
              ],
            ),
    );

    final incomeCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: _buildIncomeCurve(),
    );

    if (!isDesktop) {
      return Column(
        children: [revenueCard, const SizedBox(height: 12), incomeCard],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: revenueCard),
        const SizedBox(width: 14),
        Expanded(flex: 4, child: incomeCard),
      ],
    );
  }

  Widget _buildRevenueBars() {
    final data = [
      ('Jan', 0.65, 0.35),
      ('Feb', 0.35, 0.55),
      ('Mar', 0.60, 0.30),
      ('Apr', 0.95, 0.45),
      ('May', 0.70, 0.25),
      ('Jun', 0.50, 0.40),
      ('Jul', 0.60, 0.30),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total Revenue',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            Row(
              children: [
                _legendDot(AppTheme.primaryBlue, '2025'),
                const SizedBox(width: 10),
                _legendDot(const Color(0xFF38BDF8), '2024'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 135,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: data.map((d) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 8,
                    height: 62 * d.$2,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 8,
                    height: 44 * d.$3,
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    d.$1,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildGrowthGauge() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppTheme.primaryBlue.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            '2025 ▾',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryBlue,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 86,
              height: 86,
              child: CircularProgressIndicator(
                value: 0.78,
                strokeWidth: 8,
                backgroundColor: AppTheme.primaryBlueLight,
                color: AppTheme.primaryBlue,
              ),
            ),
            const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '78%',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  'Growth',
                  style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          '62% Company Growth',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '2025: 32.5k',
              style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
            SizedBox(width: 10),
            Text(
              '2024: 41.2k',
              style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIncomeCurve() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _pillTab('INCOME', true),
            const SizedBox(width: 6),
            _pillTab('EXPENSES', false),
            const SizedBox(width: 6),
            _pillTab('PROFIT', false),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'Total Income',
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 2),
        const Text(
          'ETB 459.1k',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 92,
          width: double.infinity,
          child: CustomPaint(painter: _AreaCurvePainter()),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jan',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
            Text(
              'Feb',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
            Text(
              'Mar',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
            Text(
              'Apr',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
            Text(
              'May',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
            Text(
              'Jun',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
            Text(
              'Jul',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _pillTab(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppTheme.primaryBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: active ? Colors.white : AppTheme.textMuted,
        ),
      ),
    );
  }

  // BOTTOM 3-CARD ROW
  Widget _buildBottomRow(bool isDesktop) {
    final cards = [
      _miniListCard('Transactions', [
        (
          'Telebirr Transfer',
          'ETB +12,400',
          Icons.account_balance_wallet_rounded,
          const Color(0xFF0EA5E9),
        ),
        (
          'CBE Invoice #104',
          'ETB +48,250',
          Icons.receipt_rounded,
          const Color(0xFF10B981),
        ),
      ]),
      _miniListCard('Top Products by Sales', [
        (
          'Teff Grade A (50kg)',
          'ETB 86,400',
          Icons.grain_rounded,
          AppTheme.primaryBlue,
        ),
        (
          'Cooking Oil 5L',
          'ETB 54,120',
          Icons.local_grocery_store_rounded,
          const Color(0xFFF59E0B),
        ),
      ]),
      _miniListCard('Top Products by Volume', [
        (
          'Wheat Flour 25kg',
          '1,240 Units',
          Icons.inventory_2_rounded,
          const Color(0xFF6366F1),
        ),
        (
          'Coffee Beans 1kg',
          '980 Units',
          Icons.coffee_rounded,
          const Color(0xFF8B5CF6),
        ),
      ]),
    ];

    if (!isDesktop) {
      return Column(
        children: cards
            .map(
              (c) =>
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
            )
            .toList(),
      );
    }

    return Row(
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 14),
        Expanded(child: cards[1]),
        const SizedBox(width: 14),
        Expanded(child: cards[2]),
      ],
    );
  }

  Widget _miniListCard(
    String title,
    List<(String, String, IconData, Color)> rows,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.more_vert_rounded,
                size: 14,
                color: AppTheme.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: r.$4.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(r.$3, size: 14, color: r.$4),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      r.$1,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    r.$2,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTheme.borderLight),
    );
  }
}

class _AreaCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, h * 0.72)
      ..cubicTo(w * 0.15, h * 0.40, w * 0.25, h * 0.85, w * 0.40, h * 0.55)
      ..cubicTo(w * 0.55, h * 0.20, w * 0.65, h * 0.45, w * 0.80, h * 0.25)
      ..cubicTo(w * 0.90, h * 0.12, w * 0.95, h * 0.30, w, h * 0.18);

    final fillPath = Path.from(path)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primaryBlue.withValues(alpha: 0.22),
          AppTheme.primaryBlue.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final linePaint = Paint()
      ..color = AppTheme.primaryBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
