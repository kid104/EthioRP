import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';

class OdooPager extends StatelessWidget {
  final String label;
  final bool canPrev;
  final bool canNext;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const OdooPager({
    super.key,
    required this.label,
    required this.canPrev,
    required this.canNext,
    this.onPrev,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 32,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderLight),
            borderRadius: BorderRadius.circular(4),
            color: AppTheme.surface,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PagerButton(
                icon: Icons.chevron_left_rounded,
                enabled: canPrev,
                onTap: onPrev,
                tooltip: 'Previous',
              ),
              Container(width: 1, height: 32, color: AppTheme.borderLight),
              _PagerButton(
                icon: Icons.chevron_right_rounded,
                enabled: canNext,
                onTap: onNext,
                tooltip: 'Next',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PagerButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;
  final String tooltip;

  const _PagerButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? AppTheme.textDark
                : AppTheme.textMuted.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}
