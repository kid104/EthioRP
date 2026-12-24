import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/app_module_model.dart';

class AppModuleCard extends StatelessWidget {
  final AppModuleModel module;
  final VoidCallback onToggleActive;
  final VoidCallback onLearnMore;
  final VoidCallback? onOpen;

  const AppModuleCard({
    super.key,
    required this.module,
    required this.onToggleActive,
    required this.onLearnMore,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon badge
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: module.iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(module.icon, color: module.iconColor, size: 28),
          ),
          const SizedBox(width: 14),
          // Details + actions
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: module.isInstalled && onOpen != null ? onOpen : onLearnMore,
                        child: Text(
                          module.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'More',
                      icon: Icon(Icons.more_vert_rounded, size: 18, color: AppTheme.textMuted),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      color: AppTheme.surface,
                      onSelected: (v) {
                        if (v == 'toggle') onToggleActive();
                        if (v == 'learn') onLearnMore();
                        if (v == 'open' && onOpen != null) onOpen!();
                      },
                      itemBuilder: (_) => [
                        if (module.isInstalled && onOpen != null)
                          PopupMenuItem(
                            value: 'open',
                            child: Text('Open ${module.title}', style: TextStyle(color: AppTheme.textDark)),
                          ),
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(
                            module.isInstalled ? 'Deactivate' : 'Activate',
                            style: TextStyle(
                              color: module.isInstalled ? AppTheme.danger : AppTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'learn',
                          child: Text('Learn More', style: TextStyle(color: AppTheme.textDark)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  module.technicalName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.accentBlue,
                    fontFamily: 'monospace',
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    if (module.isInstalled)
                      OutlinedButton(
                        onPressed: onToggleActive,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: BorderSide(color: AppTheme.danger.withValues(alpha: 0.45)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: const Size(0, 32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        child: const Text('Deactivate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      )
                    else
                      ElevatedButton(
                        onPressed: onToggleActive,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: AppTheme.textOnPrimary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          minimumSize: const Size(0, 32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        child: const Text('Activate', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onLearnMore,
                      style: TextButton.styleFrom(
                        backgroundColor: AppTheme.surfaceMuted,
                        foregroundColor: AppTheme.textDark,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Learn More', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
