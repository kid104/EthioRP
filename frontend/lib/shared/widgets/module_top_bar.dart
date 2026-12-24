import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

/// Odoo-style module top bar showing the menu toggle, active module name,
/// sub-feature tabs (e.g., Contacts | Categories), and trailing actions (e.g., Profile).
class ModuleTopBar extends StatelessWidget {
  final IconData moduleIcon;
  final String moduleTitle;
  final List<String> tabs;
  final int activeTabIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onAppsPressed;
  final List<Widget>? trailingActions;

  const ModuleTopBar({
    super.key,
    required this.moduleIcon,
    required this.moduleTitle,
    required this.tabs,
    required this.activeTabIndex,
    required this.onTabSelected,
    this.onAppsPressed,
    this.trailingActions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowBlack.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (onAppsPressed != null)
            IconButton(
              onPressed: onAppsPressed,
              tooltip: 'Menu',
              icon: Icon(Icons.menu_rounded, color: AppTheme.surface, size: 22),
            ),
          Icon(moduleIcon, color: AppTheme.surface, size: 20),
          const SizedBox(width: 8),
          Text(
            moduleTitle,
            style: TextStyle(
              color: AppTheme.surface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(tabs.length, (i) {
                  final active = i == activeTabIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => onTabSelected(i),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: active
                              ? AppTheme.textOnPrimary.withValues(alpha: 0.18)
                              : AppTheme.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tabs[i],
                          style: TextStyle(
                            color: AppTheme.surface,
                            fontSize: 13.5,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          if (trailingActions != null) ...trailingActions!,
        ],
      ),
    );
  }
}
