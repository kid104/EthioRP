import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class ModulesGridSection extends StatelessWidget {
  final bool isDesktop;
  const ModulesGridSection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final modules = [
      (
        Icons.inventory_2_outlined,
        'Inventory Management',
        'Track stock levels, item variants, and stock movements in real time without relying on error-prone spreadsheets.',
      ),
      (
        Icons.point_of_sale_outlined,
        'Sales Recording',
        'Record daily sales, generate simple receipts, and keep customer transaction history accurate and easy to trace.',
      ),
      (
        Icons.shopping_bag_outlined,
        'Purchasing',
        'Manage purchase orders, stock-in records, and supplier deliveries in one connected workflow.',
      ),
      (
        Icons.groups_outlined,
        'Customers & Suppliers',
        'Store and search contact details, order history, and supplier records from a single directory.',
      ),
      (
        Icons.badge_outlined,
        'Employee Records & RBAC',
        'Maintain basic staff records and control access with role-based permissions for owners, managers, and staff.',
      ),
      (
        Icons.bar_chart_outlined,
        'Basic Reporting',
        'View clear summaries of sales, stock levels, and purchasing activity to support timely business decisions.',
      ),
    ];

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
          child: Column(
            children: [
              const Text(
                'Everything You Need, In One System',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: const Text(
                  'Focused on the essential workflows of Ethiopian SMEs—with an isolated AI-assisted feature that supports decisions without blocking daily operations.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppTheme.textMuted,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: modules.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  mainAxisExtent: 195,
                ),
                itemBuilder: (_, i) {
                  final m = modules[i];
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.bgTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(m.$1, color: AppTheme.primaryBlue, size: 26),
                        const SizedBox(height: 14),
                        Text(
                          m.$2,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            m.$3,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textMuted,
                              height: 1.45,
                            ),
                          ),
                        ),
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Learn More',
                              style: TextStyle(
                                color: AppTheme.primaryBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: AppTheme.primaryBlue,
                              size: 14,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
