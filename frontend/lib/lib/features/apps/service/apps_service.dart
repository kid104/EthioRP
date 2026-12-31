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

  static List<AppModuleModel> defaultModules() =>  [
    AppModuleModel(key:'contacts',technicalName:'contacts',title:'Contacts',description:'Centralize customers, suppliers, companies, and contact persons.',icon:Icons.contacts_rounded,iconColor:AppTheme.primaryBlue,isInstalled:true,shellIndex:2),
    AppModuleModel(key:'employees',technicalName:'hr',title:'Employees',description:'Manage staff profiles, departments, job titles, and skills.',icon:Icons.badge_rounded,iconColor:AppTheme.purple,isInstalled:true,shellIndex:3),
    AppModuleModel(key:'inventory',technicalName:'stock',title:'Inventory',description:'Manage warehouses, stock locations, transfers, and replenishment.',icon:Icons.inventory_2_rounded,iconColor:AppTheme.orange,isInstalled:true,shellIndex:4),
    AppModuleModel(key:'crm',technicalName:'crm',title:'CRM',description:'Manage leads, opportunities, pipelines, activities, and follow-ups.',icon:Icons.handshake_rounded,iconColor:AppTheme.teal,shellIndex:5),
    AppModuleModel(key:'sales',technicalName:'sale_management',title:'Sales',description:'Manage quotations, sales orders, and customer sales records.',icon:Icons.trending_up_rounded,iconColor:AppTheme.warning,shellIndex:6),
    AppModuleModel(key:'purchase',technicalName:'purchase',title:'Purchase',description:'Manage supplier quotations, purchase orders, and receipts.',icon:Icons.shopping_bag_rounded,iconColor:AppTheme.purpleDeep,shellIndex:7),
    AppModuleModel(key:'invoicing',technicalName:'account',title:'Invoicing',description:'Manage customer invoices, supplier bills, and payment statuses.',icon:Icons.receipt_long_rounded,iconColor:AppTheme.accentBlue,shellIndex:8),
    AppModuleModel(key:'accounting',technicalName:'accounting',title:'Accounting',description:'Manage the chart of accounts, journals, double-entry posting, and financial reports.',icon:Icons.account_balance_rounded,iconColor:AppTheme.primaryBlue,shellIndex:9),
    AppModuleModel(key:'point_of_sale',technicalName:'point_of_sale',title:'Point of Sale',description:'Record retail sessions, orders, payments, and cashier transactions.',icon:Icons.storefront_rounded,iconColor:AppTheme.danger,shellIndex:10),
    AppModuleModel(key:'expenses',technicalName:'hr_expense',title:'Expenses',description:'Submit, review, approve, and track employee expenses.',icon:Icons.request_quote_rounded,iconColor:AppTheme.orange,shellIndex:11),
    AppModuleModel(key:'manufacturing',technicalName:'mrp',title:'Manufacturing',description:'Track production orders, components, and finished goods.',icon:Icons.precision_manufacturing_rounded,iconColor:AppTheme.purple,shellIndex:12),
    AppModuleModel(key:'quality',technicalName:'quality',title:'Quality',description:'Record inspections, quality checks, defects, and corrective actions.',icon:Icons.verified_rounded,iconColor:AppTheme.success,shellIndex:13),
    AppModuleModel(key:'settings',technicalName:'settings',title:'System Settings',description:'Maintain system configuration and operational settings.',icon:Icons.settings_rounded,iconColor:AppTheme.textMuted,shellIndex:14),
    AppModuleModel(key:'reports',technicalName:'reports',title:'Reports & Analytics',description:'Maintain report definitions and management analysis records.',icon:Icons.analytics_rounded,iconColor:AppTheme.teal,shellIndex:15),
    AppModuleModel(key:'users_roles',technicalName:'users_roles',title:'Users & Roles',description:'Manage user administration records and role definitions.',icon:Icons.admin_panel_settings_rounded,iconColor:AppTheme.primaryBlue,shellIndex:16),
    AppModuleModel(key:'products',technicalName:'product',title:'Products',description:'Manage product and service catalog, pricing, variants, and inventory settings.',icon:Icons.inventory_2_rounded,iconColor:AppTheme.orange,isInstalled:true,shellIndex:17),
  ];
}
