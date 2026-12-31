import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'menu_side_bar.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/contacts/pages/contacts_screen.dart';
import '../../features/employees/pages/employees_screen.dart';
import '../../features/inventory/pages/inventory_screen.dart';
import '../../features/accounting/pages/accounting_screen.dart';
import '../../features/invoicing/invoicing_screen.dart';
import '../../features/expenses/expenses_screen.dart';
import '../../features/workspaces/pages/operational_module_screens.dart';
import '../../features/workspaces/pages/products_screen.dart';
import '../../features/landing/landing_page.dart';
import '../../features/apps/models/app_module_model.dart';
import '../../features/apps/pages/apps_screen.dart';
import '../../features/apps/service/apps_service.dart';
import '../../shared/widgets/module_top_bar.dart';
import '../../features/authentication/widgets/profile_dialog.dart';

class AppShell extends StatefulWidget {
  final Map<String, dynamic>? user;

  const AppShell({super.key, this.user});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0; // 0 = Dashboard, 1 = Apps, 2 = Contacts
  final Set<int> _visitedIndices = {0};
  bool _isCollapsed = false;
  late List<AppModuleModel> _modules;

  Map<String, dynamic>? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user != null ? Map<String, dynamic>.from(widget.user!) : null;
    _modules = AppsService.defaultModules();
    _loadModuleStates();
  }

  String get _fullName => (_currentUser?['fullName'] as String? ?? '').trim();
  String get _email => (_currentUser?['email'] as String? ?? '').trim();

  String get _initials {
    final name = _fullName;
    if (name.isEmpty) return 'U';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _loadModuleStates() async {
    try {
      final states = await AppsService.fetchModuleStates();
      if (!mounted) return;
      setState(() {
        _modules = _modules.map((m) {
          if (states.containsKey(m.key)) {
            return m.copyWith(isInstalled: states[m.key]!);
          }
          return m;
        }).toList();
        final activeIndexes = _modules
            .where((m) => m.isInstalled && m.shellIndex != null)
            .map((m) => m.shellIndex!)
            .toSet();
        if (_selectedIndex >= 2 && !activeIndexes.contains(_selectedIndex)) {
          _selectedIndex = 1;
        }
      });
    } catch (_) {
      // Keep defaults if backend is unreachable
    }
  }

  Future<void> _toggleModule(String key) async {
    final target = _modules.firstWhere((m) => m.key == key);
    final newState = !target.isInstalled;

    setState(() {
      _modules = _modules
          .map((m) => m.key == key ? m.copyWith(isInstalled: newState) : m)
          .toList();
      final activeIndexes = _modules
          .where((m) => m.isInstalled && m.shellIndex != null)
          .map((m) => m.shellIndex!)
          .toSet();
      if (_selectedIndex >= 2 && !activeIndexes.contains(_selectedIndex)) {
        _selectedIndex = 1;
      }
    });

    try {
      await AppsService.setModuleState(key, newState);
    } catch (e) {
      if (!mounted) return;
      // Revert if backend save failed
      setState(() {
        _modules = _modules
            .map((m) => m.key == key ? m.copyWith(isInstalled: !newState) : m)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save module state: $e')),
      );
    }
  }

  Future<void> _openProfileDialog() async {
    if (_currentUser == null) return;
    final updated = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProfileDialog(user: _currentUser!),
    );
    if (updated != null && mounted) {
      setState(() => _currentUser = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    }
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LandingPage()),
      (route) => false,
    );
  }

  Widget _profileMenu({required bool onDarkBar}) {
    final bgColor = onDarkBar
        ? AppTheme.textOnPrimary.withValues(alpha: 0.22)
        : AppTheme.primaryBlue.withValues(alpha: 0.12);
    final fgColor = onDarkBar ? AppTheme.textOnPrimary : AppTheme.primaryBlue;

    return PopupMenuButton<String>(
      tooltip: _fullName.isEmpty ? 'Profile' : _fullName,
      offset: const Offset(0, 44),
      color: AppTheme.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppTheme.borderLight),
      ),
      onSelected: (value) {
        if (value == 'profile') _openProfileDialog();
        if (value == 'logout') _logout();
      },
      itemBuilder: (_) => [
        if (_fullName.isNotEmpty || _email.isNotEmpty)
          PopupMenuItem<String>(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_fullName.isNotEmpty)
                  Text(
                    _fullName,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                if (_email.isNotEmpty)
                  Text(
                    _email,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        if (_fullName.isNotEmpty || _email.isNotEmpty)
          const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 18, color: AppTheme.textDark),
              const SizedBox(width: 10),
              Text(
                'Profile',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: AppTheme.danger),
              SizedBox(width: 10),
              Text(
                'Log out',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.danger,
                ),
              ),
            ],
          ),
        ),
      ],
      child: CircleAvatar(
        radius: 16,
        backgroundColor: bgColor,
        child: Text(
          _initials,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: fgColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgTint,
      body: Stack(
        children: [
          // 1. Main content always fills the full width (no re-layout lag when sidebar toggles)
          Positioned.fill(
            left: 0,
            child: Column(
              children: [
                if (_selectedIndex <= 1)
                  _simpleTopBar(),
                Expanded(child: _buildActivePage()),
              ],
            ),
          ),

          // 2. Dim backdrop when sidebar is open (click outside to close)
          if (!_isCollapsed)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isCollapsed = true),
                child: Container(color: AppTheme.modalScrim),
              ),
            ),

          // 3. Sidebar slides smoothly on/off-screen on its own layer
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            top: 0,
            bottom: 0,
            left: _isCollapsed ? -240 : 0,
            width: 240,
            child: RepaintBoundary(
              child: MenuSideBar(
                selectedIndex: _selectedIndex,
                isCollapsed: false,
                activeModules: _modules.where((m) => m.isInstalled).toList(),
                onItemSelected: (i) => setState(() {
                  _selectedIndex = i;
                  _visitedIndices.add(i);
                  _isCollapsed = true;
                }),
                onToggleCollapse: () => setState(() => _isCollapsed = true),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivePage() {
    final maxIndex = _modules.map((m) => m.shellIndex ?? 0).fold<int>(4, (a, b) => a > b ? a : b);
    final children = List<Widget>.generate(maxIndex + 1, (index) {
      if (index == 0) return _visitedIndices.contains(0) ? const Padding(padding: EdgeInsets.all(24), child: DashboardScreen()) : const SizedBox.shrink();
      if (index == 1) return _visitedIndices.contains(1) ? AppsScreen(modules: _modules, onToggleModule: _toggleModule, onOpenModule: (i) => setState(() { _selectedIndex = i; _visitedIndices.add(i); })) : const SizedBox.shrink();
      if (index == 2) return _visitedIndices.contains(2) ? ContactsScreen(onBackToApps: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 3) return _visitedIndices.contains(3) ? EmployeesScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 4) return _visitedIndices.contains(4) ? InventoryScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 8) return _visitedIndices.contains(8) ? InvoicingScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 9) return _visitedIndices.contains(9) ? AccountingScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 11) return _visitedIndices.contains(11) ? ExpensesScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 5) return _visitedIndices.contains(5) ? CrmScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 6) return _visitedIndices.contains(6) ? SalesScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 7) return _visitedIndices.contains(7) ? PurchaseScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 10) return _visitedIndices.contains(10) ? PosScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 12) return _visitedIndices.contains(12) ? ManufacturingScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 13) return _visitedIndices.contains(13) ? QualityScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 14) return _visitedIndices.contains(14) ? SystemSettingsScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 15) return _visitedIndices.contains(15) ? ReportsScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 16) return _visitedIndices.contains(16) ? UsersRolesScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      if (index == 17) return _visitedIndices.contains(17) ? ProductsScreen(onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed), trailingActions: [_profileMenu(onDarkBar: true)]) : const SizedBox.shrink();
      final matching = _modules.where((m) => m.shellIndex == index).toList();
      final module = matching.isEmpty ? null : matching.first;
      if (module == null || !_visitedIndices.contains(index)) return const SizedBox.shrink();
      return const SizedBox.shrink();
    });
    return IndexedStack(index: _selectedIndex <= maxIndex ? _selectedIndex : 0, children: children);
  }

  Widget _simpleTopBar() {
    final isDashboard = _selectedIndex == 0;
    return ModuleTopBar(
      moduleIcon: isDashboard
          ? Icons.dashboard_rounded
          : Icons.grid_view_rounded,
      moduleTitle: isDashboard ? 'Dashboard' : 'Apps',
      tabs: const [],
      activeTabIndex: 0,
      onTabSelected: (_) {},
      onAppsPressed: () => setState(() => _isCollapsed = !_isCollapsed),
      trailingActions: [
        IconButton(
          onPressed: () => setState(() => _selectedIndex = 1),
          tooltip: 'Apps',
          icon: const Icon(
            Icons.grid_view_outlined,
            size: 19,
            color: AppTheme.textOnPrimary,
          ),
        ),
        const SizedBox(width: 6),
        _profileMenu(onDarkBar: true),
      ],
    );
  }

  Widget _buildAppsGrid() {
    return Align(
      alignment: Alignment.topLeft,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          InkWell(
            onTap: () => setState(() => _selectedIndex = 2),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 240,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.contacts_rounded,
                      color: AppTheme.primaryBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Contacts',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Customers, suppliers & companies',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _selectedIndex = 3),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 240,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.badge_rounded,
                      color: AppTheme.primaryBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Employees',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Staff, departments & skills',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
