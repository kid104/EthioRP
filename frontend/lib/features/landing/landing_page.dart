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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
                LandingNavbar(
                  isDesktop: isDesktop,
                  onGetStartedTap: () =>
                      AuthDialog.show(context, initialMode: AuthMode.login),
                ),
                HeroSection(
                  isDesktop: isDesktop,
                  onGetStartedTap: () =>
                      AuthDialog.show(context, initialMode: AuthMode.signup),
                  onDemoTap: () =>
                      AuthDialog.show(context, initialMode: AuthMode.login),
                ),
                WorkflowBenefitsSection(
                  isDesktop: isDesktop,
                  scrollController: _scrollController,
                ),
                PowerfulModulesBanner(isDesktop: isDesktop),
                ModulesGridSection(isDesktop: isDesktop),
                BusinessCompanionSection(isDesktop: isDesktop),
                TrustHubSection(isDesktop: isDesktop),
                FaqSection(isDesktop: isDesktop),
                ContactSection(isDesktop: isDesktop),
                ReadyCtaSection(
                  isDesktop: isDesktop,
                  onRequestDemo: () =>
                      AuthDialog.show(context, initialMode: AuthMode.login),
                ),
                const LandingFooter(),
              ],
            ),
          );
        },
      ),
    );
  }
}
