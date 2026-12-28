import 'package:material_ui/material_ui.dart';
import '../datasource/apps_datasource.dart';
import '../models/app_module_model.dart';
import '../../../core/theme/app_theme.dart';

class AppsService {
  AppsService._();

  static final AppsDatasource _ds = AppsDatasource();

  static Future<Map<String, bool>> fetchModuleStates() => _ds.fetchModuleStates();

  static Future<bool> setModuleState(String key, bool installed) =>
      _ds.setModuleState(key, installed);

  static List<AppModuleModel> defaultModules() {
    return const [
      AppModuleModel(
        key: 'contacts',
        technicalName: 'contacts',
        title: 'Contacts',
        description:
            'Centralize your customers, suppliers, companies, and contact persons in one place. Organize with tags, regions, industries, and quick CSV exports.',
        icon: Icons.contacts_rounded,
        iconColor: AppTheme.primaryBlue,
        isInstalled: true,
        shellIndex: 2,
      ),
      AppModuleModel(
        key: 'employees',
        technicalName: 'hr',
        title: 'Employees',
        description:
            'Manage staff profiles, departments, job titles, skills inventory, and photos across your organization with Kanban and List views.',
        icon: Icons.badge_rounded,
        iconColor: AppTheme.purple,
        isInstalled: true,
        shellIndex: 3,
      ),
      AppModuleModel(
        key: 'sales',
        technicalName: 'sale_management',
        title: 'Sales',
        description:
            'Track quotations, sales orders, customer pipelines, and invoicing handoffs to close deals faster across your business.',
        icon: Icons.trending_up_rounded,
        iconColor: AppTheme.warning,
        isInstalled: false,
      ),
      AppModuleModel(
        key: 'crm',
        technicalName: 'crm',
        title: 'CRM',
        description:
            'Organize leads, opportunities, follow-up activities, and conversion forecasts in a visual pipeline built for growing teams.',
        icon: Icons.handshake_rounded,
        iconColor: AppTheme.teal,
        isInstalled: false,
      ),
      AppModuleModel(
        key: 'inventory',
        technicalName: 'stock',
        title: 'Inventory',
        description:
            'Monitor stock levels, warehouses, transfers, and reorder rules in real time to avoid stockouts and overstocking.',
        icon: Icons.inventory_2_rounded,
        iconColor: AppTheme.orange,
        isInstalled: true,
        shellIndex: 4,
      ),
      AppModuleModel(
        key: 'invoicing',
        technicalName: 'account',
        title: 'Invoicing',
        description:
            'Create professional invoices, track customer payments, manage due dates, and get clear visibility into receivables.',
        icon: Icons.receipt_long_rounded,
        iconColor: AppTheme.accentBlue,
        isInstalled: false,
      ),
      AppModuleModel(
        key: 'purchase',
        technicalName: 'purchase',
        title: 'Purchase',
        description:
            'Streamline requests for quotation, purchase orders, supplier bills, and receiving workflows in one unified view.',
        icon: Icons.shopping_bag_rounded,
        iconColor: AppTheme.purpleDeep,
        isInstalled: true,
        shellIndex: 5,
      ),
      AppModuleModel(
        key: 'point_of_sale',
        technicalName: 'point_of_sale',
        title: 'Point of Sale',
        description:
            'Fast, reliable retail and checkout interface that syncs orders and stock levels directly with your ERP.',
        icon: Icons.storefront_rounded,
        iconColor: AppTheme.danger,
        isInstalled: false,
      ),
      AppModuleModel(
        key: 'project',
        technicalName: 'project',
        title: 'Project',
        description:
            'Plan projects, assign tasks, track milestones, and collaborate with your team from kickoff to delivery.',
        icon: Icons.task_alt_rounded,
        iconColor: AppTheme.success,
        isInstalled: false,
      ),
    ];
  }
}
