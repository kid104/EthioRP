import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class PowerfulModulesBanner extends StatefulWidget {
  final bool isDesktop;
  const PowerfulModulesBanner({super.key, required this.isDesktop});

  @override
  State<PowerfulModulesBanner> createState() => _PowerfulModulesBannerState();
}

class _PowerfulModulesBannerState extends State<PowerfulModulesBanner> {
  final List<String> _modules = const [
    'Inventory Management',
    'Sales Recording',
    'Purchasing',
    'Customer & Supplier Records',
    'Employee Records',
    'Basic Reporting',
  ];

  int _moduleIndex = 0;
  int _charIndex = 0;
  bool _isDeleting = false;
  bool _showCursor = true;

  Timer? _typingTimer;
  Timer? _cursorTimer;

  @override
  void initState() {
    super.initState();

    // Blinking cursor timer
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) {
        setState(() => _showCursor = !_showCursor);
      }
    });

    _scheduleNextTick(const Duration(milliseconds: 300));
  }

  void _scheduleNextTick(Duration delay) {
    _typingTimer?.cancel();
    _typingTimer = Timer(delay, _tick);
  }

  void _tick() {
    if (!mounted) return;
    final currentWord = _modules[_moduleIndex];

    setState(() {
      if (!_isDeleting) {
        if (_charIndex < currentWord.length) {
          _charIndex++;
          _scheduleNextTick(const Duration(milliseconds: 85));
        } else {
          // Pause when word is fully typed
          _isDeleting = true;
          _scheduleNextTick(const Duration(milliseconds: 1400));
        }
      } else {
        if (_charIndex > 0) {
          _charIndex--;
          _scheduleNextTick(const Duration(milliseconds: 45));
        } else {
          // Move to next module
          _isDeleting = false;
          _moduleIndex = (_moduleIndex + 1) % _modules.length;
          _scheduleNextTick(const Duration(milliseconds: 300));
        }
      }
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleText = _modules[_moduleIndex].substring(0, _charIndex);
    final double fontSize = widget.isDesktop ? 32 : 22;

    return Container(
      width: double.infinity,
      color: AppTheme.bgTint,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isDesktop ? 64 : 20,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isDesktop ? 40 : 20,
              vertical: widget.isDesktop ? 44 : 32,
            ),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              children: [
                const Text(
                  'Powerful Modules of EthioRP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Simplify operations with ',
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      visibleText,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    AnimatedOpacity(
                      opacity: _showCursor ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 120),
                      child: Container(
                        width: 2.5,
                        height: fontSize * 1.1,
                        margin: const EdgeInsets.only(left: 2),
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
