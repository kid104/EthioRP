import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import 'widgets/dashboard_sidebar.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic>? user;

  const DashboardScreen({super.key, this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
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
              child: DashboardSidebar(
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
            DashboardSidebar(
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
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _selectedIndex == 0
                        ? _emptyDashboard()
                        : _emptyApps(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
            onPressed: () {},
            icon: const Icon(Icons.translate_rounded, size: 19),
            color: AppTheme.textDark,
          ),
          IconButton(
            onPressed: () => setState(() => _selectedIndex = 1),
            icon: const Icon(Icons.grid_view_outlined, size: 19),
            color: AppTheme.textDark,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.light_mode_outlined, size: 19),
            color: AppTheme.textDark,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, size: 20),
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

  Widget _emptyDashboard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget _emptyApps() {
    return const Center(
      child: Text(
        'Apps page — modules will appear here.',
        style: TextStyle(
          fontSize: 15,
          color: AppTheme.textMuted,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
