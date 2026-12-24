import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ethiorp_logo_text.dart';

class LandingNavbar extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback? onAboutTap;
  final VoidCallback? onFeaturesTap;
  final VoidCallback? onContactTap;
  final VoidCallback? onGetStartedTap;

  const LandingNavbar({
    super.key,
    required this.isDesktop,
    this.onAboutTap,
    this.onFeaturesTap,
    this.onContactTap,
    this.onGetStartedTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 14,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const EthioRpLogoText(fontSize: 26),
              if (isDesktop)
                Row(
                  children: [
                    _navLink('About', onAboutTap),
                    _navLink('Features', onFeaturesTap),
                    _navLink('Contact', onContactTap),
                  ],
                ),
              ElevatedButton.icon(
                onPressed: onGetStartedTap ?? () {},
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Get Started'),
                iconAlignment: IconAlignment.end,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navLink(String title, VoidCallback? onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: TextButton(
        onPressed: onTap ?? () {},
        child: Text(
          title,
          style: TextStyle(
            color: AppTheme.textDark,
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
