import 'package:material_ui/material_ui.dart';

import 'widgets/contact_section.dart';
import 'widgets/faq_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/landing_footer.dart';
import 'widgets/landing_navbar.dart';
import 'widgets/modules_grid_section.dart';
import 'widgets/workflow_benefits_section.dart';
import 'widgets/powerful_modules_banner.dart';
import 'widgets/business_companion_section.dart';
import 'widgets/trust_hub_section.dart';
import 'widgets/ready_cte_section.dart';
import '../authentication/widgets/auth_dialog.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOutCubic,
      alignment: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 960;
          return SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                RepaintBoundary(
                  child: LandingNavbar(
                    isDesktop: isDesktop,
                    onAboutTap: () => _scrollToSection(_aboutKey),
                    onFeaturesTap: () => _scrollToSection(_featuresKey),
                    onContactTap: () => _scrollToSection(_contactKey),
                    onGetStartedTap: () =>
                        AuthDialog.show(context, initialMode: AuthMode.login),
                  ),
                ),
                RepaintBoundary(
                  child: HeroSection(
                    isDesktop: isDesktop,
                    onGetStartedTap: () =>
                        AuthDialog.show(context, initialMode: AuthMode.signup),
                    onDemoTap: () =>
                        AuthDialog.show(context, initialMode: AuthMode.login),
                  ),
                ),
                RepaintBoundary(
                  child: Container(
                    key: _aboutKey,
                    child: WorkflowBenefitsSection(
                      isDesktop: isDesktop,
                      scrollController: _scrollController,
                    ),
                  ),
                ),
                RepaintBoundary(
                  child: Container(
                    key: _featuresKey,
                    child: PowerfulModulesBanner(isDesktop: isDesktop),
                  ),
                ),
                RepaintBoundary(
                  child: ModulesGridSection(isDesktop: isDesktop),
                ),
                RepaintBoundary(
                  child: BusinessCompanionSection(isDesktop: isDesktop),
                ),
                RepaintBoundary(
                  child: TrustHubSection(isDesktop: isDesktop),
                ),
                RepaintBoundary(
                  child: FaqSection(isDesktop: isDesktop),
                ),
                RepaintBoundary(
                  child: Container(
                    key: _contactKey,
                    child: ContactSection(isDesktop: isDesktop),
                  ),
                ),
                RepaintBoundary(
                  child: ReadyCtaSection(
                    isDesktop: isDesktop,
                    onRequestDemo: () =>
                        AuthDialog.show(context, initialMode: AuthMode.login),
                  ),
                ),
                const RepaintBoundary(child: LandingFooter()),
              ],
            ),
          );
        },
      ),
    );
  }
}
