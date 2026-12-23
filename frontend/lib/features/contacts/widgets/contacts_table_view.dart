import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/contact_model.dart';
import '../utils/contact_image_helper.dart';

class ContactsTableView extends StatelessWidget {
  final List<ContactModel> contacts;
  final ValueChanged<ContactModel> onOpenContact;
  final ValueChanged<ContactModel> onRestoreContact;

  const ContactsTableView({
    super.key,
    required this.contacts,
    required this.onOpenContact,
    required this.onRestoreContact,
  });

  Widget _buildAvatar(ContactModel c) {
    final provider = ContactImageHelper.imageProviderFromValue(c.imageUrl);
    return CircleAvatar(
      radius: 14,
      backgroundColor: c.contactType == 'COMPANY'
          ? const Color(0xFF84A93C)
          : AppTheme.primaryBlue.withValues(alpha: 0.15),
      backgroundImage: provider,
      onBackgroundImageError: provider != null ? (_, __) {} : null,
      child: provider != null
          ? null
          : Text(
              c.initials,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: c.contactType == 'COMPANY'
                    ? Colors.white
                    : AppTheme.primaryBlue,
              ),
            ),
    );
  }

  Widget _tagBadge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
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
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columnSpacing: 24,
                  headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
                  columns: const [
                    DataColumn(
                      label: Text('Name',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataColumn(
                      label: Text('Email',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataColumn(
                      label: Text('Phone',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataColumn(
                      label: Text('TIN',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataColumn(
                      label: Text('Country',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataColumn(
                      label: Text('Tags',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    DataColumn(
                      label: Text('Actions',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                  rows: contacts.map((c) {
                    return DataRow(
                      onSelectChanged: (_) => onOpenContact(c),
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAvatar(c),
                              const SizedBox(width: 10),
                              Text(c.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        DataCell(Text(c.email ?? '')),
                        DataCell(Text(c.phone ?? c.mobile ?? '')),
                        DataCell(Text(c.tinNumber ?? '')),
                        DataCell(Text(c.country)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!c.active)
                                _tagBadge('Archived', const Color(0xFFDC2626)),
                              if (c.isCustomer)
                                _tagBadge('Customer', const Color(0xFF2563EB)),
                              if (c.isSupplier)
                                _tagBadge('Supplier', const Color(0xFFD97706)),
                            ],
                          ),
                        ),
                        DataCell(
                          c.active
                              ? IconButton(
                                  tooltip: 'Edit',
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: () => onOpenContact(c),
                                )
                              : TextButton.icon(
                                  onPressed: () => onRestoreContact(c),
                                  icon: const Icon(Icons.unarchive_outlined,
                                      size: 16),
                                  label: const Text('Restore'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppTheme.primaryBlue,
                                  ),
                                ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
