import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/contact_model.dart';
import '../utils/contact_image_helper.dart';
import '../../../shared/widgets/fullscreen_image_viewer.dart';

class ContactsCardGridView extends StatelessWidget {
  final List<ContactModel> contacts;
  final ValueChanged<ContactModel> onOpenContact;
  final ValueChanged<ContactModel> onRestoreContact;

  const ContactsCardGridView({
    super.key,
    required this.contacts,
    required this.onOpenContact,
    required this.onRestoreContact,
  });

  Widget _buildSquareImage(BuildContext context, ContactModel c, {double size = 90}) {
    final provider = ContactImageHelper.imageProviderFromValue(c.imageUrl);
    final isCompany = c.contactType == 'COMPANY';
    final fallbackColor = isCompany
        ? const Color(0xFF94A33A)
        : AppTheme.primaryBlue.withValues(alpha: 0.14);

    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fallbackColor,
        borderRadius: BorderRadius.circular(2),
        border: provider != null
            ? Border.all(color: AppTheme.borderLight.withValues(alpha: 0.6))
            : null,
        image: provider != null
            ? DecorationImage(image: provider, fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: provider != null
          ? null
          : Text(
              c.initials,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w500,
                color: isCompany ? AppTheme.textOnPrimary : AppTheme.primaryBlue,
              ),
            ),
    );

    if (provider == null) return box;

    return GestureDetector(
      onTap: () => FullscreenImageViewer.open(
        context,
        imageProvider: provider,
        title: c.name,
      ),
      child: box,
    );
  }

  Widget _tagBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceMuted,
      child: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 390,
          mainAxisExtent: 158,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: contacts.length,
        itemBuilder: (context, i) {
          final c = contacts[i];
          final locationParts = [
            if (c.city != null && c.city!.trim().isNotEmpty) c.city!.trim(),
            if (c.country.trim().isNotEmpty) c.country.trim(),
          ];
          final locationText = locationParts.join(', ');
          final phoneText = (c.phone != null && c.phone!.trim().isNotEmpty)
              ? c.phone!.trim()
              : (c.mobile?.trim() ?? '');

          return Material(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              onTap: () => onOpenContact(c),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSquareImage(context, c),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: AppTheme.textDark,
                                    height: 1.2,
                                  ),
                                ),
                                if (c.email != null &&
                                    c.email!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.mail_rounded,
                                          size: 13.5,
                                          color: AppTheme.primaryBlue),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          c.email!.trim(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppTheme.textDark),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (phoneText.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      const Icon(Icons.phone_rounded,
                                          size: 13.5,
                                          color: AppTheme.primaryBlue),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          phoneText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppTheme.textDark),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (locationText.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_rounded,
                                          size: 13.5,
                                          color: AppTheme.primaryBlue),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          locationText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppTheme.textDark),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (!c.active ||
                                    c.isCustomer ||
                                    c.isSupplier) ...[
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: [
                                      if (!c.active)
                                        _tagBadge('Archived',
                                            AppTheme.danger),
                                      if (c.isCustomer)
                                        _tagBadge('Customer',
                                            AppTheme.success),
                                      if (c.isSupplier)
                                        _tagBadge('Supplier',
                                            AppTheme.warning),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!c.active)
                          TextButton.icon(
                            onPressed: () => onRestoreContact(c),
                            icon:
                                const Icon(Icons.unarchive_outlined, size: 15),
                            label: const Text('Restore',
                                style: TextStyle(fontSize: 12)),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.primaryBlue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 0),
                              minimumSize: const Size(0, 24),
                            ),
                          ),
                        const Spacer(),
                        const Icon(Icons.schedule_rounded,
                            size: 16, color: AppTheme.textMuted),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
