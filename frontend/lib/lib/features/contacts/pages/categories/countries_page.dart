import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/contact_model.dart';
import '../../widgets/category_page_scaffold.dart';

class CountriesPage extends StatefulWidget {
  final List<ContactModel> contacts;

  const CountriesPage({super.key, required this.contacts});

  @override
  State<CountriesPage> createState() => _CountriesPageState();
}

class _CountriesPageState extends State<CountriesPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _rows(String q) {
    final Map<String, List<ContactModel>> grouped = {};
    for (final c in widget.contacts) {
      final key = c.country.trim().isEmpty ? 'Unspecified' : c.country.trim();
      grouped.putIfAbsent(key, () => []).add(c);
    }
    final rows = grouped.entries.map((e) {
      return {
        'country': e.key,
        'count': e.value.length,
        'companies': e.value.where((c) => c.contactType == 'COMPANY').length,
        'individuals': e.value.where((c) => c.contactType != 'COMPANY').length,
        'names': e.value.map((c) => c.name).join(', '),
      };
    }).toList()
      ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

    return rows.where((r) {
      if (q.isEmpty) return true;
      return r['country'].toString().toLowerCase().contains(q) ||
          r['names'].toString().toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows(_searchCtrl.text.trim().toLowerCase());
    return CategoryPageScaffold(
      title: 'Countries',
      subtitle: 'Distribution of registered contacts by country',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      recordCount: rows.length,
      hasAnyContacts: widget.contacts.isNotEmpty,
      table: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
        columns: const [
          DataColumn(
              label: Text('Country',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('Total', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Companies',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Individuals',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Contacts',
                  style: TextStyle(fontWeight: FontWeight.w700))),
        ],
        rows: rows
            .map((r) => DataRow(cells: [
                  DataCell(Text(r['country'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text('${r['count']}')),
                  DataCell(Text('${r['companies']}')),
                  DataCell(Text('${r['individuals']}')),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Text(r['names'] as String,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ]))
            .toList(),
      ),
    );
  }
}
