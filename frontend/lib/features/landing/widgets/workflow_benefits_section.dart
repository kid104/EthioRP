import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class WorkflowBenefitsSection extends StatefulWidget {
  final bool isDesktop;
  final ScrollController? scrollController;

  const WorkflowBenefitsSection({
    super.key,
    required this.isDesktop,
    this.scrollController,
  });

  @override
  State<WorkflowBenefitsSection> createState() =>
      _WorkflowBenefitsSectionState();
}

class _WorkflowBenefitsSectionState extends State<WorkflowBenefitsSection>
    with SingleTickerProviderStateMixin {
  final GlobalKey _sectionKey = GlobalKey();
  late final AnimationController _controller;
  bool _hasAnimated = false;

  static const _items = [
    (
      'one_click_quotation.jpeg',
      'One-Click Quotation',
      'Generate professional quotations instantly – one click, no hassle, no delays, efficiency.',
    ),
    (
      'digital_inventory_control.jpeg',
      'Digital Inventory Control',
      'Track, manage, and update inventory in real-time - no spreadsheets, no confusion, just smart control.',
    ),
    (
      'smart_flow_requisitions.jpeg',
      'Smart Flow of Sales, Purchase & Material Requisitions',
      'Connect sales, purchase, and requisitions in one smart flow - seamless, automated, always in sync.',
    ),
    (
      'cross_device_access.jpeg',
      'Works on Any Device',
      'Access your records from a phone at the shop counter, a tablet, or a laptop – smooth, responsive, and always in sync.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    widget.scrollController?.addListener(_checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_checkVisibility);
    _controller.dispose();
    super.dispose();
  }

  void _checkVisibility() {
    if (_hasAnimated || !mounted) return;
    final ctx = _sectionKey.currentContext;
    if (ctx == null) return;

    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final position = box.localToGlobal(Offset.zero);
    final viewportHeight = MediaQuery.of(context).size.height;

    // Trigger once the top of the section enters the lower 85% of the screen
    if (position.dy < viewportHeight * 0.5) {
      _hasAnimated = true;
      widget.scrollController?.removeListener(_checkVisibility);
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: _sectionKey,
      width: double.infinity,
      color: AppTheme.bgTint,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isDesktop ? 64 : 20,
        vertical: 64,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: widget.isDesktop ? 2 : 1,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              mainAxisExtent: widget.isDesktop ? 360 : 380,
            ),
            itemBuilder: (_, i) {
              final item = _items[i];

              // Stagger each card's animation window
              final start = i * 0.2;
              final end = (start + 0.45).clamp(0.0, 1.0);
              final curved = CurvedAnimation(
                parent: _controller,
                curve: Interval(start, end, curve: Curves.easeOutCubic),
              );

              return AnimatedBuilder(
                animation: curved,
                builder: (_, child) {
                  return Opacity(
                    opacity: curved.value,
                    child: Transform.translate(
                      offset: Offset(0, 32 * (1 - curved.value)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.textDark.withValues(alpha: 0.03),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: double.infinity,
                            child: Image.asset(
                              'assets/images/${item.$1}',
                              fit: BoxFit.cover,
                                cacheWidth: 640,
                              alignment: Alignment.center,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  'Illustration: ${item.$1}',
                                  style: TextStyle(
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMuted,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
