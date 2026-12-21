import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class LandingFooter extends StatelessWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.bgTint,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: const Center(
        child: Text(
          'Copyright © 2026 All Rights Reserved. Powered by EthioRP',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
        ),
      ),
    );
  }
}
