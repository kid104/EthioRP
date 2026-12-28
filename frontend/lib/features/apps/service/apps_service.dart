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
    ];
  }
}
