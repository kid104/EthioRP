import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

class ReloadIconButton extends StatefulWidget {
  final Future<void> Function() onReload;
  final Color color;
  final double size;
  final String tooltip;

  const ReloadIconButton({
    super.key,
    required this.onReload,
    this.color = AppTheme.textOnPrimary,
    this.size = 20,
    this.tooltip = 'Reload',
  });

  @override
  State<ReloadIconButton> createState() => _ReloadIconButtonState();
}

class _ReloadIconButtonState extends State<ReloadIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reloading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handlePressed() async {
    if (_reloading) return;
    setState(() => _reloading = true);
    _controller.repeat();
    try {
      await widget.onReload().timeout(const Duration(seconds: 15));
    } catch (_) {
      // Ignore timeout/errors here so the spinner never gets stuck
    } finally {
      if (mounted) {
        _controller.stop();
        _controller.reset();
        setState(() => _reloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _reloading ? 'Reloading...' : widget.tooltip,
      onPressed: _reloading ? null : _handlePressed,
      icon: RotationTransition(
        turns: _controller,
        child: Icon(
          Icons.refresh_rounded,
          size: widget.size,
          color: _reloading
              ? widget.color.withValues(alpha: 0.7)
              : widget.color,
        ),
      ),
    );
  }
}
