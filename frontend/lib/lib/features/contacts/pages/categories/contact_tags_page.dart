import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/contact_model.dart';
import '../../widgets/category_page_scaffold.dart';

class ContactTagsPage extends StatefulWidget {
  final List<ContactModel> contacts;

  const ContactTagsPage({super.key, required this.contacts});

  @override
  State<ContactTagsPage> createState() => _ContactTagsPageState();
}

class _ContactTagsPageState extends State<ContactTagsPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _rows(String q) {
    final active = widget.contacts.where((c) => c.active).toList();
    final items = <Map<String, dynamic>>[
      {
        'name': 'Customer',
        'category': 'Sales',
        'color': 0xFF2563EB,
        'count': active.where((c) => c.isCustomer).length,
        'members': active
            .where((c) => c.isCustomer)
            .map((c) => c.name)
            .join(', '),
      },
      {
        'name': 'Supplier',
        'category': 'Purchasing',
        'color': 0xFFD97706,
        'count': active.where((c) => c.isSupplier).length,
        'members': active
            .where((c) => c.isSupplier)
            .map((c) => c.name)
            .join(', '),
      },
      {
        'name': 'Both (Customer & Supplier)',
        'category': 'Partner',
        'color': 0xFF16A34A,
        'count': active.where((c) => c.isCustomer && c.isSupplier).length,
        'members': active
            .where((c) => c.isCustomer && c.isSupplier)
            .map((c) => c.name)
            .join(', '),
      },
      {
        'name': 'Untagged',
        'category': 'General',
        'color': 0xFF64748B,
        'count': active.where((c) => !c.isCustomer && !c.isSupplier).length,
        'members': active
            .where((c) => !c.isCustomer && !c.isSupplier)
            .map((c) => c.name)
            .join(', '),
      },
      {
        'name': 'Archived',
        'category': 'Status',
        'color': 0xFFDC2626,
        'count': widget.contacts.where((c) => !c.active).length,
        'members': widget.contacts
            .where((c) => !c.active)
            .map((c) => c.name)
            .join(', '),
      },
    ];
    return items.where((r) {
      if (q.isEmpty) return true;
      return r['name'].toString().toLowerCase().contains(q) ||
          r['category'].toString().toLowerCase().contains(q) ||
          r['members'].toString().toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows(_searchCtrl.text.trim().toLowerCase());
    return CategoryPageScaffold(
      title: 'Contact Tags',
      subtitle: 'Contacts grouped by Customer / Supplier / Status tags',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      recordCount: rows.length,
      hasAnyContacts: widget.contacts.isNotEmpty,
      table: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
        columns: const [
          DataColumn(
              label: Text('Tag', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Category',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('Color', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('Count', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Contacts',
                  style: TextStyle(fontWeight: FontWeight.w700))),
        ],
        rows: rows
            .map((t) => DataRow(cells: [
                  DataCell(Text(t['name'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(t['category'] as String)),
                  DataCell(
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Color(t['color'] as int),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  DataCell(Text('${t['count']}')),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Text(
                        (t['members'] as String).isEmpty
                            ? '—'
                            : t['members'] as String,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ]))
            .toList(),
      ),
    );
  }
}
