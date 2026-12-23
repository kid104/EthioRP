import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/contact_model.dart';
import '../../widgets/category_page_scaffold.dart';

class RegionsStatesPage extends StatefulWidget {
  final List<ContactModel> contacts;

  const RegionsStatesPage({super.key, required this.contacts});

  @override
  State<RegionsStatesPage> createState() => _RegionsStatesPageState();
}

class _RegionsStatesPageState extends State<RegionsStatesPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _rows(String q) {
    final Map<String, List<ContactModel>> grouped = {};
    for (final c in widget.contacts) {
      final region = (c.region?.trim().isNotEmpty ?? false)
          ? c.region!.trim()
          : 'Unspecified';
      final city = (c.city?.trim().isNotEmpty ?? false) ? c.city!.trim() : '—';
      final country =
          c.country.trim().isEmpty ? 'Unspecified' : c.country.trim();
      final key = '$region|$city|$country';
      grouped.putIfAbsent(key, () => []).add(c);
    }
    final rows = grouped.entries.map((e) {
      final parts = e.key.split('|');
      return {
        'region': parts[0],
        'city': parts[1],
        'country': parts[2],
        'count': e.value.length,
        'names': e.value.map((c) => c.name).join(', '),
      };
    }).toList()
      ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

    return rows.where((r) {
      if (q.isEmpty) return true;
      return r['region'].toString().toLowerCase().contains(q) ||
          r['city'].toString().toLowerCase().contains(q) ||
          r['country'].toString().toLowerCase().contains(q) ||
          r['names'].toString().toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows(_searchCtrl.text.trim().toLowerCase());
    return CategoryPageScaffold(
      title: 'Regions / States',
      subtitle: 'Distribution of registered contacts by city & region',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      recordCount: rows.length,
      hasAnyContacts: widget.contacts.isNotEmpty,
      table: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
        columns: const [
          DataColumn(
              label: Text('Region / State',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('City', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Country',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('Count', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Contacts',
                  style: TextStyle(fontWeight: FontWeight.w700))),
        ],
        rows: rows
            .map((r) => DataRow(cells: [
                  DataCell(Text(r['region'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(r['city'] as String)),
                  DataCell(Text(r['country'] as String)),
                  DataCell(Text('${r['count']}')),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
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
