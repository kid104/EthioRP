import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class EthiorpLandingPage extends StatefulWidget {
  const EthiorpLandingPage({super.key});

  @override
  State<EthiorpLandingPage> createState() => _EthiorpLandingPageState();
}

class _EthiorpLandingPageState extends State<EthiorpLandingPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              // Sticky Top Navigation Bar
              _TopNavBar(
                onToggleTheme: () => setState(() => AppColors.toggleTheme()),
              ),
              // Main Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: const Column(
                    children: [
                      _HeroSection(),
                      _TrustedBrandsSection(),
                      _FeatureHighlightsSection(),
                      _ModulesBannerSection(),
                      _EverythingYouNeedSection(),
                      _CompanionSection(),
                      _TrustDiagramSection(),
                      _FaqSection(),
                      _ContactSection(),
                      _BottomCtaSection(),
                      _FooterSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
        ],
      ),
    );
  }
}

/// Reusable ETHIORP gradient wordmark
class _EthiorpLogo extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;

  const _EthiorpLogo({this.fontSize = 20, this.fontWeight = FontWeight.w900});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => AppColors.brandGradient.createShader(bounds),
      child: Text(
        'ETHIORP',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: AppColors.textOnPrimary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. TOP NAVIGATION BAR
// ---------------------------------------------------------------------------
class _TopNavBar extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const _TopNavBar({required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(horizontal: isWide ? 64 : 16),
      decoration: BoxDecoration(
        color: AppColors.navBar,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const _EthiorpLogo(fontSize: 22),
          const Spacer(),
          if (isWide) ...[
            TextButton(
              onPressed: () {},
              child: Text(
                'About',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () {},
              child: Text(
                'Features',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () {},
              child: Text(
                'Contact',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
          const Spacer(),
          
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Text('Get Started'),
            label: const Icon(Icons.arrow_forward, size: 16),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. HERO SECTION
// ---------------------------------------------------------------------------
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final headlineSize = width > 700 ? 48.0 : 30.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            children: [
              // Pill badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'New',
                        style: TextStyle(
                          color: AppColors.textOnPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'All-in-One ERP Solution',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Main Headline
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: headlineSize,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.15,
                  ),
                  children: [
                    const TextSpan(text: 'Streamline workflow\nwith '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: _EthiorpLogo(
                        fontSize: headlineSize,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const TextSpan(text: ' smart solution'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 520,
                child: Text(
                  'Manage sales, inventory, finance, and more with one smart ERP platform built to simplify and scale your business.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // CTA Buttons
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Text('Get Started'),
                    label: const Icon(Icons.arrow_forward, size: 16),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textOnPrimary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Request Demo'),
                  ),
                ],
              ),
              const SizedBox(height: 44),
              // Dashboard Mockup Frame
              Container(
                width: double.infinity,
                height: width > 700 ? 520 : 320,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderStrong),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: const _DashboardMockup(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DASHBOARD MOCKUP (Matches image_d50c9f.png)
// ---------------------------------------------------------------------------
class _DashboardMockup extends StatelessWidget {
  const _DashboardMockup();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. LEFT SIDEBAR
            const _MockupSidebar(),

            // 2. MAIN CONTENT AREA
            Expanded(
              child: Container(
                color: AppColors.background,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Column(
                  children: [
                    // Top Search Bar Row
                    const _MockupTopBar(),
                    const SizedBox(height: 14),

                    // KPI Stat Cards Row (5 cards)
                    Row(
                      children: const [
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.receipt_long_outlined,
                            label: 'Revenue',
                            value: 'ETB 8,96,456',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.shopping_cart_outlined,
                            label: 'Sales Orders',
                            value: '10,962',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.pending_actions_outlined,
                            label: 'Pending Invoices',
                            value: '956',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.inventory_2_outlined,
                            label: 'Pending Deliveries',
                            value: '789',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.category_outlined,
                            label: 'Inventory Items',
                            value: '6.4M',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Middle Charts Row (Total Revenue + Total Income)
                    const Expanded(
                      flex: 5,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 63, child: _TotalRevenueCard()),
                          SizedBox(width: 12),
                          Expanded(flex: 37, child: _TotalIncomeCard()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Bottom Partial Row (Transactions + Top Products)
                    const SizedBox(
                      height: 82,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 32,
                            child: _BottomPreviewCard(
                              title: 'Transactions',
                              subtitle: 'Paypal · Send money',
                              trailing: '+82.6 USD',
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            flex: 34,
                            child: _BottomPreviewCard(
                              title: 'Top Products by ',
                              highlight: 'Sales',
                              subtitle: 'Oneplus Nord',
                              trailing: '\$98,348',
                              icon: Icons.smartphone_outlined,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            flex: 34,
                            child: _BottomPreviewCard(
                              title: 'Top Products by ',
                              highlight: 'Volume',
                              subtitle: 'ENVY Laptop',
                              trailing: '12.4k',
                              icon: Icons.laptop_mac_outlined,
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
        ),

        // Soft bottom fade-out gradient overlay
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 90,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withValues(alpha: 0.0),
                    AppColors.background.withValues(alpha: 0.85),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
        ),

        // Collapse chevron pill sitting on the sidebar border
        Positioned(
          left: 170,
          top: 24,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: const Icon(
              Icons.chevron_left,
              size: 14,
              color: AppColors.textOnPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// SIDEBAR
// ---------------------------------------------------------------------------
class _MockupSidebar extends StatelessWidget {
  const _MockupSidebar();

  static const _modules = [
    (Icons.shopping_cart_outlined, 'Business Intelligence'),
    (Icons.account_balance_wallet_outlined, 'Accounts'),
    (Icons.inventory_outlined, 'Inventory'),
    (Icons.request_quote_outlined, 'Sales Quotation'),
    (Icons.phone_in_talk_outlined, 'Enquiry'),
    (Icons.lightbulb_outline, 'Lead'),
    (Icons.shopping_bag_outlined, 'Purchase Order'),
    (Icons.grid_view_outlined, 'Material Requisition'),
    (Icons.local_shipping_outlined, 'Dispatch'),
    (Icons.verified_user_outlined, 'Production'),
    (Icons.groups_outlined, 'Buyers & Suppliers'),
    (Icons.bar_chart_outlined, 'Reports'),
    (Icons.people_outline, 'Meetings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 6, bottom: 16),
            child: _EthiorpLogo(fontSize: 18),
          ),
          // Active Dashboard Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.activePillBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.home_outlined,
                  size: 15,
                  color: AppColors.isDark
                      ? AppColors.textOnPrimary
                      : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.isDark
                        ? AppColors.textOnPrimary
                        : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              'YOUR MODULES',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.textHint,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                children: _modules.map((m) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6.5,
                    ),
                    child: Row(
                      children: [
                        Icon(m.$1, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            m.$2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TOP SEARCH BAR
// ---------------------------------------------------------------------------
class _MockupTopBar extends StatelessWidget {
  const _MockupTopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Text(
            'Search (Ctrl+/)',
            style: TextStyle(fontSize: 11.5, color: AppColors.textHint),
          ),
          const Spacer(),
          Icon(Icons.translate, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Icon(
            Icons.grid_view_outlined,
            size: 15,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.dark_mode_outlined,
            size: 15,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.notifications_outlined,
            size: 15,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 12),
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: AppColors.iconBadgeBg,
                child: Icon(Icons.person, size: 16, color: AppColors.primary),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.whatsapp,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 1.2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// KPI CARD
// ---------------------------------------------------------------------------
class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 15, color: AppColors.textSecondary),
              ),
              const Spacer(),
              Icon(Icons.more_vert, size: 14, color: AppColors.textHint),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TOTAL REVENUE CARD (Dual Bar Chart + Growth Radial Gauge)
// ---------------------------------------------------------------------------
class _TotalRevenueCard extends StatelessWidget {
  const _TotalRevenueCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Left: Bar Chart
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Total Revenue',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.more_vert,
                        size: 15,
                        color: AppColors.textHint,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _legendDot(AppColors.primary, '2025'),
                      const SizedBox(width: 12),
                      _legendDot(AppColors.borderStrong, '2024'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _DualBarChartPainter(
                        primaryColor: AppColors.primary,
                        secondaryColor: AppColors.borderStrong,
                        labelColor: AppColors.textHint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Divider
          Container(width: 1, color: AppColors.border),
          // Right: Growth Gauge
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '2025',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_drop_down,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: CustomPaint(
                      painter: _RadialGaugePainter(
                        progress: 0.78,
                        activeColor: AppColors.primary,
                        trackColor: AppColors.activePillBg,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '78%',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Growth',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '62% Company Growth',
                    style: TextStyle(fontSize: 9.5, color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _miniYearStat(Icons.currency_rupee, '2025', 'ETB 32.5k'),
                      _miniYearStat(
                        Icons.account_balance_wallet_outlined,
                        '2024',
                        'ETB 41.2k',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 9.5, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _miniYearStat(IconData icon, String year, String amount) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.surfaceSecondary,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 12, color: AppColors.textMuted),
        ),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              year,
              style: TextStyle(fontSize: 8.5, color: AppColors.textHint),
            ),
            Text(
              amount,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TOTAL INCOME CARD (Tabs + Smooth Area Line Chart)
// ---------------------------------------------------------------------------
class _TotalIncomeCard extends StatelessWidget {
  const _TotalIncomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'INCOME',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'EXPENSES',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'PROFIT',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Total Income',
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            'ETB 459.1k',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _SmoothAreaChartPainter(
                lineColor: AppColors.primary,
                labelColor: AppColors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BOTTOM PREVIEW CARD
// ---------------------------------------------------------------------------
class _BottomPreviewCard extends StatelessWidget {
  final String title;
  final String? highlight;
  final String subtitle;
  final String trailing;
  final IconData icon;

  const _BottomPreviewCard({
    required this.title,
    this.highlight,
    required this.subtitle,
    required this.trailing,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  children: [
                    TextSpan(text: title),
                    if (highlight != null)
                      TextSpan(
                        text: highlight,
                        style: const TextStyle(color: AppColors.primary),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(Icons.more_vert, size: 14, color: AppColors.textHint),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 14, color: AppColors.textMuted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  subtitle,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                ),
              ),
              Text(
                trailing,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CUSTOM PAINTERS FOR CHARTS
// ---------------------------------------------------------------------------
class _DualBarChartPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;
  final Color labelColor;

  _DualBarChartPainter({
    required this.primaryColor,
    required this.secondaryColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];
    final pos = [0.55, 0.22, 0.45, 0.85, 0.52, 0.38, 0.26];
    final neg = [0.35, 0.52, 0.25, 0.42, 0.14, 0.50, 0.45];

    final chartBottom = size.height - 18;
    final zeroY = chartBottom * 0.56;
    final barW = 7.0;
    final step = size.width / months.length;

    final pPaint = Paint()..color = primaryColor;
    final sPaint = Paint()..color = secondaryColor;

    for (int i = 0; i < months.length; i++) {
      final cx = step * i + step / 2;

      // Positive blue bar
      final pH = zeroY * pos[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - barW / 2, zeroY - pH - 2, barW, pH),
          const Radius.circular(4),
        ),
        pPaint,
      );

      // Negative grey bar
      final nH = (chartBottom - zeroY) * neg[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - barW / 2, zeroY + 4, barW, nH),
          const Radius.circular(4),
        ),
        sPaint,
      );

      // Month label
      final tp = TextPainter(
        text: TextSpan(
          text: months[i],
          style: TextStyle(fontSize: 8.5, color: labelColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, size.height - 12));
    }
  }

  @override
  bool shouldRepaint(covariant _DualBarChartPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor;
}

class _RadialGaugePainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _RadialGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const totalTicks = 28;
    const startAngle = 2.4;
    const sweepTotal = 4.6;
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2;
    final innerR = outerR - 8;

    final paint = Paint()
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < totalTicks; i++) {
      final t = i / (totalTicks - 1);
      final angle = startAngle + sweepTotal * t;
      paint.color = t <= progress ? activeColor : trackColor;

      final p1 = Offset(
        center.dx + innerR * cos(angle),
        center.dy + innerR * sin(angle),
      );
      final p2 = Offset(
        center.dx + outerR * cos(angle),
        center.dy + outerR * sin(angle),
      );
      canvas.drawLine(p1, p2, paint);
    }
  }

  double cos(double r) => _trigCos(r);
  double sin(double r) => _trigSin(r);

  static double _trigCos(double x) {
    // Taylor approximation avoids extra imports if dart:math isn't imported
    x = x % (2 * 3.141592653589793);
    if (x > 3.141592653589793) x -= 2 * 3.141592653589793;
    final x2 = x * x;
    return 1 - x2 / 2 + (x2 * x2) / 24 - (x2 * x2 * x2) / 720;
  }

  static double _trigSin(double x) {
    return _trigCos(x - 1.5707963267948966);
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) =>
      oldDelegate.activeColor != activeColor;
}

class _SmoothAreaChartPainter extends CustomPainter {
  final Color lineColor;
  final Color labelColor;

  _SmoothAreaChartPainter({required this.lineColor, required this.labelColor});

  @override
  void paint(Canvas canvas, Size size) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];
    final vals = [0.42, 0.62, 0.44, 0.88, 0.54, 0.74, 0.56];

    final chartBottom = size.height - 18;
    final step = size.width / (vals.length - 1);

    final points = List.generate(
      vals.length,
      (i) => Offset(step * i, chartBottom * (1 - vals[i])),
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(size.width, chartBottom)
      ..lineTo(0, chartBottom)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartBottom));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, strokePaint);

    // Highlighted end dot
    canvas.drawCircle(points.last, 4.5, Paint()..color = lineColor);
    canvas.drawCircle(points.last, 2.0, Paint()..color = Colors.white);

    // Month labels
    for (int i = 0; i < months.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: months[i],
          style: TextStyle(fontSize: 8.5, color: labelColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(points[i].dx - tp.width / 2, size.height - 12));
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothAreaChartPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

// ---------------------------------------------------------------------------
// 3. TRUSTED BRANDS
// ---------------------------------------------------------------------------
class _TrustedBrandsSection extends StatelessWidget {
  const _TrustedBrandsSection();

  @override
  Widget build(BuildContext context) {
    final brands = [
      'SHREE ANAND SALES',
      'SKAI CERAMICS',
      'AC CERAMICS',
      'SHREE ANAND',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
      child: Column(
        children: [
          Text(
            'Trusted by These Leading Brands',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: brands.map((name) {
              return Container(
                width: 210,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. FEATURE HIGHLIGHTS (Asymmetric Bento Grid — Rebranded to ETHIORP)
// ---------------------------------------------------------------------------
class _FeatureHighlightsSection extends StatelessWidget {
  const _FeatureHighlightsSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 720;

            final card1 = _FeatureBentoCard(
              title: 'One-Click Quotation',
              description: 'Generate professional quotations instantly — one click, no hassle, no delays, efficiency.',
              visual: _SpeechBubbleVisual(
                bubbles: const [
                  _BubbleData(
                    parts: [
                      TextSpan(
                        text: 'Quotations? ',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      TextSpan(
                        text: 'Just one click and done. That’s how we roll with ETHIORP!',
                      ),
                    ],
                    alignment: Alignment.topRight,
                  ),
                ],
                icon: Icons.tablet_mac_rounded,
                iconAlignment: Alignment.bottomLeft,
              ),
            );

            final card2 = _FeatureBentoCard(
              title: 'Digital Inventory Control',
              description: 'Track, manage, and update inventory in real-time - no spreadsheets, no confusion, just smart control.',
              visual: _SpeechBubbleVisual(
                bubbles: const [
                  _BubbleData(
                    parts: [
                      TextSpan(
                        text: 'ETHIORP ',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      TextSpan(
                        text: 'fixed that for me - it’s all digital, clean, and auto-updated!',
                      ),
                    ],
                    alignment: Alignment.topRight,
                  ),
                  _BubbleData(
                    parts: [
                      TextSpan(
                        text: 'Inventory ',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      TextSpan(
                        text: 'sheets are a mess every time I update them!',
                      ),
                    ],
                    alignment: Alignment.bottomLeft,
                  ),
                ],
                icon: Icons.laptop_mac_rounded,
                iconAlignment: Alignment.bottomRight,
              ),
            );

            final card3 = _FeatureBentoCard(
              title: 'Smart Flow of Sales, Purchase & Material Requisitions',
              description: 'Connect sales, purchase, and requisitions in one smart flow - seamless, automated, always in sync.',
              visual: _SpeechBubbleVisual(
                bubbles: const [
                  _BubbleData(
                    parts: [
                      TextSpan(
                        text: 'I always lose track when sales, purchase, and requisitions aren’t connected!',
                      ),
                    ],
                    alignment: Alignment.topLeft,
                  ),
                  _BubbleData(
                    parts: [
                      TextSpan(text: 'Not with '),
                      TextSpan(
                        text: 'ETHIORP ',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      TextSpan(
                        text: '— it syncs sales, purchase, and material flow in real-time!',
                      ),
                    ],
                    alignment: Alignment.topRight,
                  ),
                ],
                icon: Icons.sync_alt_rounded,
                iconAlignment: Alignment.bottomCenter,
              ),
            );

            final card4 = _FeatureBentoCard(
              title: 'Auto-Generated Reports',
              description: 'Auto-generated reports delivered instantly - no manual work, just clear, accurate insights.',
              visual: _ReportsMiniVisual(),
            );

            if (!isWide) {
              return Column(
                children: [
                  card1,
                  const SizedBox(height: 20),
                  card2,
                  const SizedBox(height: 20),
                  card3,
                  const SizedBox(height: 20),
                  card4,
                ],
              );
            }

            return Column(
              children: [
                // Row 1: Narrow (4) + Wide (6)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: card1),
                    const SizedBox(width: 24),
                    Expanded(flex: 6, child: card2),
                  ],
                ),
                const SizedBox(height: 24),
                // Row 2: Wide (6) + Narrow (4)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: card3),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: card4),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FeatureBentoCard extends StatelessWidget {
  final String title;
  final String description;
  final Widget visual;

  const _FeatureBentoCard({
    required this.title,
    required this.description,
    required this.visual,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 220,
              width: double.infinity,
              color: AppColors.iconBadgeBg,
              padding: const EdgeInsets.all(14),
              child: visual,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleData {
  final List<TextSpan> parts;
  final Alignment alignment;

  const _BubbleData({required this.parts, required this.alignment});
}

class _SpeechBubbleVisual extends StatelessWidget {
  final List<_BubbleData> bubbles;
  final IconData icon;
  final Alignment iconAlignment;

  const _SpeechBubbleVisual({
    required this.bubbles,
    required this.icon,
    required this.iconAlignment,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Subtle background icon anchor (replace with Image.asset later if desired)
        Align(
          alignment: iconAlignment,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 36, color: AppColors.primary),
          ),
        ),
        // Speech bubbles
        ...bubbles.map(
          (b) => Align(
            alignment: b.alignment,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 230),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderStrong),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                  children: b.parts,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportsMiniVisual extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final heights = [28.0, 48.0, 62.0, 38.0];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            children: const [
              TextSpan(text: 'The '),
              TextSpan(
                text: 'Reports',
                style: TextStyle(color: AppColors.primary),
              ),
              TextSpan(
                text: ' are ready even before I ask for them - all clean, accurate, and automatic!',
              ),
            ],
          ),
        ),
        const Spacer(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Mini bar chart card
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: heights
                    .map(
                      (h) => Container(
                        width: 10,
                        height: h,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const Spacer(),
            Icon(Icons.analytics_outlined, size: 48, color: AppColors.primary),
          ],
        ),
      ],
    );
  }
}
// ---------------------------------------------------------------------------
// 5. MODULES BANNER
// ---------------------------------------------------------------------------
class _ModulesBannerSection extends StatelessWidget {
  const _ModulesBannerSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Powerful Modules of ',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const _EthiorpLogo(fontSize: 15, fontWeight: FontWeight.w800),
                ],
              ),
              const SizedBox(height: 8),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  children: const [
                    TextSpan(text: 'Simplify operations with '),
                    TextSpan(
                      text: 'Purchase Order',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. EVERYTHING YOU NEED, IN ONE SYSTEM (3x3 GRID)
// ---------------------------------------------------------------------------
class _EverythingYouNeedSection extends StatelessWidget {
  const _EverythingYouNeedSection();

  @override
  Widget build(BuildContext context) {
    final modules = [
      (
        'Quotation',
        'Easily create, send, and manage professional quotations with custom pricing and item details.',
        Icons.description_outlined,
      ),
      (
        'Purchase Order',
        'Streamline procurement with structured purchase orders, vendor tracking, and approvals.',
        Icons.shopping_cart_outlined,
      ),
      (
        'Invoice',
        'Generate GST-compliant invoices instantly and manage billing seamlessly across customers and vendors.',
        Icons.receipt_long_outlined,
      ),
      (
        'Party Ledger',
        'Monitor transactions, outstanding balances, and account history for all parties in one place.',
        Icons.account_balance_wallet_outlined,
      ),
      (
        'Inventory Control',
        'Track stock levels in real time, manage multiple warehouses, and avoid overstock or stockouts.',
        Icons.layers_outlined,
      ),
      (
        'Delivery Challan',
        'Create delivery challans linked to orders and shipments to ensure smooth goods movement.',
        Icons.local_shipping_outlined,
      ),
      (
        'Credit Note',
        'Issue credit notes for returns, discounts, or adjustments with ease and keep financial records accurate.',
        Icons.credit_card_outlined,
      ),
      (
        'Debit Note',
        'Handle debit notes for supplier returns or billing corrections while maintaining clear account tracking.',
        Icons.note_alt_outlined,
      ),
      (
        'Advanced Reports',
        'Get powerful insights with customizable reports on sales, purchases, inventory, and finances.',
        Icons.analytics_outlined,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Column(
          children: [
            Text(
              'Everything You Need, In One System',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 32),
            LayoutBuilder(
              builder: (context, constraints) {
                int cols = constraints.maxWidth > 800
                    ? 3
                    : constraints.maxWidth > 500
                    ? 2
                    : 1;
                final cardWidth =
                    (constraints.maxWidth - (cols - 1) * 20) / cols;

                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: modules.map((m) {
                    return Container(
                      width: cardWidth,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.iconBadgeBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              m.$3,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            m.$1,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            m.$2,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Learn More',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7. SMART BUSINESS COMPANION SECTION
// ---------------------------------------------------------------------------
class _CompanionSection extends StatelessWidget {
  const _CompanionSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 720;

            final leftText = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Smart Business\nCompanion',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'ETHIORP is a cloud-based ERP solution designed for growing businesses. For over 3 years, it has streamlined operations across HR, finance, and inventory. It\'s fast, scalable, and easy to use.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textMuted,
                    height: 1.6,
                  ),
                ),
              ],
            );

            final rightCard = Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _companionRow(
                    Icons.description_outlined,
                    'One-Click Quotation',
                    'Generate and send quotes in seconds.',
                    false,
                  ),
                  const SizedBox(height: 14),
                  _companionRow(
                    Icons.bar_chart_rounded,
                    'Automated Reports',
                    'Get custom reports delivered automatically, daily.',
                    true,
                  ),
                  const SizedBox(height: 14),
                  _companionRow(
                    Icons.inventory_2_outlined,
                    'Digital Inventory',
                    'Track stock in real-time with accuracy.',
                    false,
                  ),
                ],
              ),
            );

            if (isWide) {
              return Row(
                children: [
                  Expanded(flex: 4, child: leftText),
                  const SizedBox(width: 48),
                  Expanded(flex: 5, child: rightCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [leftText, const SizedBox(height: 24), rightCard],
            );
          },
        ),
      ),
    );
  }

  Widget _companionRow(
    IconData icon,
    String title,
    String subtitle,
    bool highlighted,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: highlighted ? AppColors.textOnPrimary : AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: highlighted ? AppColors.primary : AppColors.textOnPrimary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: highlighted
                        ? AppColors.textOnPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: highlighted
                        ? AppColors.textOnPrimaryMuted
                        : AppColors.textMuted,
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

// ---------------------------------------------------------------------------
// 8. TRUST & ARCHITECTURE DIAGRAM
// ---------------------------------------------------------------------------
class _TrustDiagramSection extends StatelessWidget {
  const _TrustDiagramSection();

  @override
  Widget build(BuildContext context) {
    final leftNodes = [
      'Quotation',
      'Purchase Order',
      'Invoice',
      'Party Ledger',
      'Inventory Control',
    ];
    final rightNodes = [
      'Delivery Challan',
      'Credit Note',
      'Debit Note',
      'Advanced Reports',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const _EthiorpLogo(fontSize: 28, fontWeight: FontWeight.w800),
                Text(
                  ' you can trust and grow with',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 680,
              child: Text(
                'Built with modern architecture and industry best practices, ETHIORP empowers your business with reliable performance, real-time insights, and the flexibility to scale confidently.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              height: 280,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: leftNodes.map((n) => _nodePill(n)).toList(),
                  ),
                  Expanded(
                    child: CustomPaint(
                      painter: _ConnectorLinesPainter(
                        lineColor: AppColors.connectorLine,
                      ),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.borderStrong),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: const _EthiorpLogo(fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: rightNodes.map((n) => _nodePill(n)).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nodePill(String label) {
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ConnectorLinesPainter extends CustomPainter {
  final Color lineColor;

  _ConnectorLinesPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    for (int i = 0; i < 5; i++) {
      final y = (size.height / 4) * i;
      final path = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(size.width * 0.25, y, center.dx, center.dy);
      canvas.drawPath(path, paint);
    }
    for (int i = 0; i < 4; i++) {
      final y = (size.height / 5) * (i + 1);
      final path = Path()
        ..moveTo(size.width, y)
        ..quadraticBezierTo(size.width * 0.75, y, center.dx, center.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorLinesPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

// ---------------------------------------------------------------------------
// 9. INTERACTIVE FAQ ACCORDION
// ---------------------------------------------------------------------------
class _FaqSection extends StatefulWidget {
  const _FaqSection();

  @override
  State<_FaqSection> createState() => _FaqSectionState();
}

class _FaqSectionState extends State<_FaqSection> {
  int _expandedIndex = 0;

  final List<(String, String)> _faqs = const [
    (
      'What makes ETHIORP different from other ERP solutions?',
      'ETHIORP is built with a focus on simplicity, speed and flexibility. It\'s cloud-based, easy to use and customizable to fit any business size or industry.',
    ),
    (
      'Is ETHIORP suitable for small and medium businesses?',
      'Yes! It is specifically designed to scale smoothly from growing SMEs to larger enterprises.',
    ),
    (
      'Can I customize modules based on my business needs?',
      'Yes, you can enable, disable, and tailor workflows and reports per department.',
    ),
    (
      'How long does it take to get started with ETHIORP?',
      'Most teams are up and running within a few days with guided onboarding.',
    ),
    (
      'Will my team need training to use ETHIORP?',
      'The interface is intuitive, and we include quick onboarding guides and live support.',
    ),
    (
      'How secure is our data on ETHIORP?',
      'All data is encrypted in transit and at rest with automated daily backups.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 56),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 720;

            final header = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Questions and Answers',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Get answers to frequently asked questions about the ERP system. Still have questions? Our support team is ready to assist — just contact us.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            );

            final list = Column(
              children: List.generate(_faqs.length, (i) {
                final isOpen = _expandedIndex == i;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () =>
                        setState(() => _expandedIndex = isOpen ? -1 : i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _faqs[i].$1,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Icon(
                                isOpen ? Icons.close : Icons.add,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                          if (isOpen) ...[
                            const SizedBox(height: 10),
                            Text(
                              _faqs[i].$2,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: header),
                  const SizedBox(width: 48),
                  Expanded(flex: 6, child: list),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [header, const SizedBox(height: 24), list],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 10. GET IN TOUCH SECTION
// ---------------------------------------------------------------------------
class _ContactSection extends StatelessWidget {
  const _ContactSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Column(
          children: [
            Text(
              'Get in Touch',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ready to transform your business? Let\'s discuss how ETHIORP can revolutionize your operations.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 36),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 720;

                final formCard = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Send us a message',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Responsive Name + Email fields to prevent horizontal overflow
                      LayoutBuilder(
                        builder: (context, fieldConstraints) {
                          if (fieldConstraints.maxWidth > 360) {
                            return Row(
                              children: [
                                Expanded(
                                  child: _field('Full Name', 'Abebe Kebede'),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _field(
                                    'Email ID',
                                    'abebe@example.com',
                                  ),
                                ),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              _field('Full Name', 'Abebe Kebede'),
                              const SizedBox(height: 14),
                              _field('Email ID', 'abebe@example.com'),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _field('Mobile Number', '+251 911 000 000'),
                      const SizedBox(height: 14),
                      _field(
                        'Message',
                        'Tell us about your business needs...',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Text('Send'),
                          label: const Icon(Icons.send_outlined, size: 16),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textOnPrimary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                final infoColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Let\'s start a conversation',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Whether you\'re ready to get started or just have questions, we\'re here to help.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _infoTile(
                      Icons.mail_outline,
                      'Email Us',
                      'info@ethiorp.com',
                      'We\'ll respond within 24 hours',
                    ),
                    const SizedBox(height: 14),
                    _infoTile(
                      Icons.phone_outlined,
                      'Call Us',
                      '+251 911 000 000',
                      'Mon–Fri, 8:30 AM to 5:30 PM EAT',
                    ),
                    const SizedBox(height: 14),
                    
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: formCard),
                      const SizedBox(width: 40),
                      Expanded(child: infoColumn),
                    ],
                  );
                }
                return Column(
                  children: [formCard, const SizedBox(height: 28), infoColumn],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: Colors.transparent,
          child: TextField(
            maxLines: maxLines,
            style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(fontSize: 12.5, color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.inputFill,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.primary, width: 1.2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoTile(IconData icon, String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textOnPrimary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 11. BOTTOM CTA BANNER
// ---------------------------------------------------------------------------
class _BottomCtaSection extends StatelessWidget {
  const _BottomCtaSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 160,
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderStrong, width: 6),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.phone_iphone,
                  size: 42,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 40),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Ready to Transform Your\nBusiness with ',
                          ),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            child: const _EthiorpLogo(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(text: '?'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Streamline your operations, boost efficiency, and scale with confidence—all in one powerful ERP platform.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Text('Request Demo'),
                      label: const Icon(Icons.arrow_forward, size: 16),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12. FOOTER
// ---------------------------------------------------------------------------
class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
      color: AppColors.navBar,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'Copyright © 2026 All Rights Reserved. Powered by ',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const _EthiorpLogo(fontSize: 12, fontWeight: FontWeight.w700),
            ],
          ),
          Text(
            'Privacy Policy',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
