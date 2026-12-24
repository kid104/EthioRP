import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'menu_side_bar.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/contacts/pages/contacts_screen.dart';
import '../../features/employees/pages/employees_screen.dart';
import '../../features/landing/landing_page.dart';

class AppShell extends StatefulWidget {
  final Map<String, dynamic>? user;

  const AppShell({super.key, this.user});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0; // 0 = Dashboard, 1 = Apps, 2 = Contacts
  bool _isCollapsed = true; // true = completely hidden off-screen

  String get _fullName => (widget.user?['fullName'] as String? ?? '').trim();
  String get _email => (widget.user?['email'] as String? ?? '').trim();

  String get _initials {
    final name = _fullName;
    if (name.isEmpty) return 'U';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LandingPage()),
      (route) => false,
    );
  }

  Widget _profileMenu({required bool onDarkBar}) {
    final bgColor = onDarkBar
        ? Colors.white.withValues(alpha: 0.22)
        : AppTheme.primaryBlue.withValues(alpha: 0.12);
    final fgColor = onDarkBar ? Colors.white : AppTheme.primaryBlue;

    return PopupMenuButton<String>(
      tooltip: _fullName.isEmpty ? 'Profile' : _fullName,
      offset: const Offset(0, 44),
      color: AppTheme.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppTheme.borderLight),
      ),
      onSelected: (value) {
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
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                if (_email.isNotEmpty)
                  Text(
                    _email,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        if (_fullName.isNotEmpty || _email.isNotEmpty)
          const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: Color(0xFFDC2626)),
              SizedBox(width: 10),
              Text(
                'Log out',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626),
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
                if (_selectedIndex != 2 && _selectedIndex != 3) _simpleTopBar(),
                Expanded(child: _buildActivePage()),
              ],
            ),
          ),

          // 2. Dim backdrop when sidebar is open (click outside to close)
          if (!_isCollapsed)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isCollapsed = true),
                child: Container(color: Colors.black.withValues(alpha: 0.18)),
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
                onItemSelected: (i) => setState(() {
                  _selectedIndex = i;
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
    switch (_selectedIndex) {
      case 0:
        return const Padding(
          padding: EdgeInsets.all(24),
          child: DashboardScreen(),
        );
      case 1:
        return Padding(
          padding: const EdgeInsets.all(24),
          child: _buildAppsGrid(),
        );
      case 2:
        return ContactsScreen(
          onBackToApps: () => setState(() => _isCollapsed = !_isCollapsed),
          trailingActions: [
            _profileMenu(onDarkBar: true),
          ],
        );
      case 3:
        return EmployeesScreen(
          onMenuPressed: () => setState(() => _isCollapsed = !_isCollapsed),
          trailingActions: [
            _profileMenu(onDarkBar: true),
          ],
        );
      default:
        return const DashboardScreen();
    }
  }

  Widget _simpleTopBar() {
    final title = _selectedIndex == 0 ? 'Dashboard' : 'Apps';
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => setState(() => _isCollapsed = !_isCollapsed),
            tooltip: 'Menu',
            icon: const Icon(Icons.menu_rounded),
            color: AppTheme.textDark,
          ),
          const SizedBox(width: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => setState(() => _selectedIndex = 1),
            tooltip: 'Apps',
            icon: const Icon(Icons.grid_view_outlined, size: 19),
            color: AppTheme.textDark,
          ),
          const SizedBox(width: 6),
          _profileMenu(onDarkBar: false),
        ],
      ),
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
                  const Text(
                    'Contacts',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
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
                  const Text(
                    'Employees',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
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
