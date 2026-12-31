
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../../features/apps/models/app_module_model.dart';

class MenuSideBar extends StatelessWidget {
  final int selectedIndex;
  final bool isCollapsed;
  final List<AppModuleModel> activeModules;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onToggleCollapse;

  const MenuSideBar({
    super.key,
    required this.selectedIndex,
    required this.isCollapsed,
    required this.activeModules,
    required this.onItemSelected,
    required this.onToggleCollapse,
  });

  @override
  Widget build(BuildContext context) {
    final targetWidth = isCollapsed ? 76.0 : 240.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: targetWidth,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          right: BorderSide(color: AppTheme.borderLight),
        ),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: targetWidth,
          maxWidth: targetWidth,
          child: Column(
            children: [
              // Header
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: isCollapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.spaceBetween,
                  children: [
                    if (!isCollapsed)
                      Text(
                        'ETHIORP',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryBlue,
                          letterSpacing: 0.6,
                        ),
                      ),
                    IconButton(
                      onPressed: onToggleCollapse,
                      tooltip: isCollapsed ? 'Open menu' : 'Close menu',
                      icon: Icon(
                        isCollapsed
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Scrollable navigation area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      _navItem(
                        index: 0,
                        icon: Icons.grid_view_rounded,
                        label: 'Dashboard',
                      ),
                      const SizedBox(height: 6),
                      _navItem(
                        index: 1,
                        icon: Icons.apps_rounded,
                        label: 'Apps',
                      ),
                      for (final m in activeModules)
                        if (m.shellIndex != null) ...[
                          const SizedBox(height: 6),
                          _navItem(
                            index: m.shellIndex!,
                            icon: m.icon,
                            label: m.title,
                          ),
                        ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = selectedIndex == index;

    return Tooltip(
      message: isCollapsed ? label : '',
      child: InkWell(
        onTap: () => onItemSelected(index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          padding: EdgeInsets.symmetric(
            horizontal: isCollapsed ? 0 : 14,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryBlueLight
                : AppTheme.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: isCollapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? AppTheme.primaryBlue
                    : AppTheme.textMuted,
              ),
              if (!isCollapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : AppTheme.textDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
