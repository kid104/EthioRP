import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'menu_side_bar.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/contacts/pages/contacts_screen.dart';

class AppShell extends StatefulWidget {
  final Map<String, dynamic>? user;

  const AppShell({super.key, this.user});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0; // 0 = Dashboard, 1 = Apps, 2 = Contacts
  bool _isCollapsed = false;

  String get _initials {
    final name = (widget.user?['fullName'] as String? ?? '').trim();
    if (name.isEmpty) return 'U';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppTheme.bgTint,
      drawer: isDesktop
          ? null
          : Drawer(
              width: 240,
              child: MenuSideBar(
                selectedIndex: _selectedIndex,
                isCollapsed: false,
                onItemSelected: (i) {
                  setState(() => _selectedIndex = i);
                  Navigator.of(context).pop();
                },
                onToggleCollapse: () => Navigator.of(context).pop(),
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            MenuSideBar(
              selectedIndex: _selectedIndex,
              isCollapsed: _isCollapsed,
              onItemSelected: (i) => setState(() => _selectedIndex = i),
              onToggleCollapse: () =>
                  setState(() => _isCollapsed = !_isCollapsed),
            ),
          Expanded(
            child: Column(
              children: [
                _topBar(isDesktop),
                Expanded(child: _buildActivePage()),
              ],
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
          onBackToApps: () => setState(() => _selectedIndex = 1),
        );
      default:
        return const DashboardScreen();
    }
  }

  Widget _topBar(bool isDesktop) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (!isDesktop)
            Builder(
              builder: (ctx) => IconButton(
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                icon: const Icon(Icons.menu_rounded),
                color: AppTheme.textDark,
              ),
            ),
          const Icon(Icons.search_rounded, size: 20, color: AppTheme.textMuted),
          const SizedBox(width: 10),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search (Ctrl+/)',
                hintStyle: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _selectedIndex = 1),
            icon: const Icon(Icons.grid_view_outlined, size: 19),
            color: AppTheme.textDark,
          ),
          const SizedBox(width: 6),
          CircleAvatar(
            radius: 17,
            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
            child: Text(
              _initials,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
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
                color: Colors.white,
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
        ],
      ),
    );
  }
}
