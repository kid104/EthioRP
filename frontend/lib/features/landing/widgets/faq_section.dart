import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class FaqSection extends StatelessWidget {
  final bool isDesktop;
  const FaqSection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      (
        'What makes EthioRP different from other ERP solutions?',
        'EthioRP is built for simplicity, speed, and Ethiopian SME workflows including ETB pricing and 15% VAT invoicing.',
      ),
      (
        'Is EthioRP suitable for small and medium businesses?',
        'Yes, it scales smoothly from single-shop retail and POS to growing wholesale and multi-warehouse teams.',
      ),
      (
        'Can I customize modules based on my business needs?',
        'Yes, you can enable only the modules your team needs without unnecessary enterprise clutter.',
      ),
      (
        'How secure is our data on EthioRP?',
        'All records are stored in your MySQL database with role-based access control and audit logs.',
      ),
    ];

    final heading = const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Questions and Answers',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Get answers to frequently asked questions about the ERP system. Still have questions? Our support team is ready to assist.',
          style: TextStyle(
            fontSize: 14.5,
            color: AppTheme.textMuted,
            height: 1.5,
          ),
        ),
      ],
    );

    final list = Column(
      children: faqs
          .map(
            (faq) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: ExpansionTile(
                shape: const Border(),
                title: Text(
                  faq.$1,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                    color: AppTheme.textDark,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(
                    faq.$2,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: heading),
                    const SizedBox(width: 40),
                    Expanded(flex: 6, child: list),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [heading, const SizedBox(height: 24), list],
                ),
        ),
      ),
    );
  }
}
