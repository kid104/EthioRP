import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/contact_model.dart';
import '../../widgets/category_page_scaffold.dart';

class CountryGroupsPage extends StatefulWidget {
  final List<ContactModel> contacts;

  const CountryGroupsPage({super.key, required this.contacts});

  @override
  State<CountryGroupsPage> createState() => _CountryGroupsPageState();
}

class _CountryGroupsPageState extends State<CountryGroupsPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _rows(String q) {
    final local = widget.contacts
        .where((c) => c.country.trim().toLowerCase() == 'ethiopia')
        .toList();
    final intl = widget.contacts
        .where((c) => c.country.trim().toLowerCase() != 'ethiopia')
        .toList();

    final rows = <Map<String, dynamic>>[
      {
        'group': 'Domestic (Ethiopia)',
        'count': local.length,
        'countries': 'Ethiopia',
        'names': local.map((c) => c.name).join(', '),
      },
      {
        'group': 'International',
        'count': intl.length,
        'countries': intl
            .map((c) =>
                c.country.trim().isEmpty ? 'Unspecified' : c.country.trim())
            .toSet()
            .join(', '),
        'names': intl.map((c) => c.name).join(', '),
      },
    ];
    return rows.where((r) {
      if (q.isEmpty) return true;
      return r['group'].toString().toLowerCase().contains(q) ||
          r['countries'].toString().toLowerCase().contains(q) ||
          r['names'].toString().toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows(_searchCtrl.text.trim().toLowerCase());
    return CategoryPageScaffold(
      title: 'Country Groups',
      subtitle:
          'Contacts grouped by geographic region (Ethiopia vs. International)',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      recordCount: rows.length,
      hasAnyContacts: widget.contacts.isNotEmpty,
      table: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
        columns: const [
          DataColumn(
              label:
                  Text('Group', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('Count', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Countries',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Contacts',
                  style: TextStyle(fontWeight: FontWeight.w700))),
        ],
        rows: rows
            .map((r) => DataRow(cells: [
                  DataCell(Text(r['group'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text('${r['count']}')),
                  DataCell(Text((r['countries'] as String).isEmpty
                      ? '—'
                      : r['countries'] as String)),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Text(
                        (r['names'] as String).isEmpty
                            ? '—'
                            : r['names'] as String,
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
