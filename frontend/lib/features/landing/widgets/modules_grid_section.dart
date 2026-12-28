import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import 'module_detail_dialog.dart';

class ModulesGridSection extends StatelessWidget {
  final bool isDesktop;
  const ModulesGridSection({super.key, required this.isDesktop});

  static const List<ModuleDetailInfo> _modules = [
    ModuleDetailInfo(
      icon: Icons.inventory_2_outlined,
      title: 'Inventory Management',
      summary:
          'Track stock levels, item variants, and stock movements in real time without relying on error-prone spreadsheets.',
      description:
          'EthioRP organizes your stock across four clear levels—Company, Warehouse, Location, and Lots/Serial Numbers—so you always know what you have, where it sits, and how it moved.',
      keyCapabilities: [
        'Manage multiple warehouses and hierarchical internal locations (e.g., WH/Stock/Shelf 1).',
        'Track GOODS by quantity, lot number, or unique serial number with full audit history.',
        'Process Receipts, Delivery Orders, and Internal Transfers with configurable backorder policies.',
        'Monitor physical inventory counts, relocate stock between locations, and export product catalogs to CSV.',
        'Automate restocking alerts with manual or automated reordering rules (Min / Max / Multiple).',
      ],
      bestFor:
          'Retailers, wholesalers, and distributors that need accurate real-time stock control without complex setup.',
    ),
    ModuleDetailInfo(
      icon: Icons.point_of_sale_outlined,
      title: 'Sales Recording',
      summary:
          'Record daily sales, generate simple receipts, and keep customer transaction history accurate and easy to trace.',
      description:
          'Built for fast day-to-day selling, Sales Recording keeps quotes, orders, and receipts connected directly to your customer directory and inventory levels.',
      keyCapabilities: [
        'Capture daily sales orders and generate clean receipts for walk-in or credit customers.',
        'Keep a complete, searchable history of customer transactions and order statuses.',
        'Automatically link confirmed sales to outgoing delivery orders to keep stock accurate.',
        'Support quick price lookups and product catalog filtering across items and categories.',
      ],
      bestFor:
          'Shops, trading businesses, and growing SMEs replacing paper receipt books or disconnected spreadsheets.',
    ),
    ModuleDetailInfo(
      icon: Icons.shopping_bag_outlined,
      title: 'Purchasing',
      summary:
          'Manage purchase orders, stock-in records, and supplier deliveries in one connected workflow.',
      description:
          'Coordinate what you buy from vendors with what arrives at your warehouse so your team never loses track of pending deliveries or supplier costs.',
      keyCapabilities: [
        'Create and track purchase orders linked to your preferred suppliers and vendor pricing.',
        'Convert incoming shipments into warehouse receipts with partial-delivery and backorder support.',
        'Trigger replenishment orders directly from low-stock reordering rules in Inventory.',
        'Maintain a clear trail of supplier deliveries and cost history for margin visibility.',
      ],
      bestFor:
          'Businesses managing frequent supplier restocks across multiple vendors or product lines.',
    ),
    ModuleDetailInfo(
      icon: Icons.groups_outlined,
      title: 'Customers & Suppliers',
      summary:
          'Store and search contact details, order history, and supplier records from a single directory.',
      description:
          'The Contacts module gives your team one unified directory for individuals, companies, customers, and suppliers—complete with local business fields and instant CSV export.',
      keyCapabilities: [
        'Classify contacts as Customers, Suppliers, or both, with company and job title details.',
        'Store TIN numbers, phone/mobile numbers, email, website, street, city, and region.',
        'Switch between active and archived records, search instantly, and export full lists to CSV.',
        'Keep notes and contact profiles organized so sales and purchasing teams stay aligned.',
      ],
      bestFor:
          'Any Ethiopian SME that wants clean, searchable customer and vendor records in one place.',
    ),
    ModuleDetailInfo(
      icon: Icons.badge_outlined,
      title: 'Employee Records & RBAC',
      summary:
          'Maintain basic staff records and control access with role-based permissions for owners, managers, and staff.',
      description:
          'Manage your team structure in one place while ensuring each person only sees and updates the parts of EthioRP relevant to their role.',
      keyCapabilities: [
        'Store employee profiles with department, manager, job title, work contact details, and contract dates.',
        'Track employee skills with progress levels and organize staff with tags.',
        'Toggle between Kanban and List views, archive former staff, and export directories to CSV.',
        'Enforce role-based access control (RBAC) across owners, managers, and operational staff.',
      ],
      bestFor:
          'Teams growing beyond a single owner-operator who need structured HR records and controlled access.',
    ),
    ModuleDetailInfo(
      icon: Icons.bar_chart_outlined,
      title: 'Basic Reporting',
      summary:
          'View clear summaries of sales, stock levels, and purchasing activity to support timely business decisions.',
      description:
          'Turn daily operational records into concise, actionable views without exporting everything to external spreadsheets just to see how the business is doing.',
      keyCapabilities: [
        'View real-time operation overviews including To Process, Late, Today, and Future counts.',
        'Audit complete stock move history down to the product, location, and lot/serial number.',
        'Export contacts, employees, and products to CSV anytime for external reporting or backups.',
        'Support isolated AI-assisted insights that help spot trends without blocking core workflows.',
      ],
      bestFor:
          'Business owners and managers who want fast operational visibility with minimal manual reporting.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
              Text(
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
                child: Text(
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
                itemCount: _modules.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  mainAxisExtent: 195,
                ),
                itemBuilder: (_, i) {
                  final m = _modules[i];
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
                        Icon(m.icon, color: AppTheme.primaryBlue, size: 26),
                        const SizedBox(height: 14),
                        Text(
                          m.title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            m.summary,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textMuted,
                              height: 1.45,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => ModuleDetailDialog.show(context, m),
                          borderRadius: BorderRadius.circular(6),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 2,
                            ),
                            child: Row(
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
                          ),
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
