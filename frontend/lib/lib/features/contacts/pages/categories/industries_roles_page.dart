import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/contact_model.dart';
import '../../widgets/category_page_scaffold.dart';

class IndustriesRolesPage extends StatefulWidget {
  final List<ContactModel> contacts;

  const IndustriesRolesPage({super.key, required this.contacts});

  @override
  State<IndustriesRolesPage> createState() => _IndustriesRolesPageState();
}

class _IndustriesRolesPageState extends State<IndustriesRolesPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, String>> _rows(String q) {
    final rows = widget.contacts.map((c) {
      return {
        'name': c.name,
        'type': c.contactType == 'COMPANY' ? 'Company' : 'Individual',
        'jobTitle': (c.jobTitle?.trim().isNotEmpty ?? false)
            ? c.jobTitle!.trim()
            : '—',
        'status': c.active ? 'Active' : 'Archived',
      };
    }).toList();
    return rows.where((r) {
      if (q.isEmpty) return true;
      return r['name']!.toLowerCase().contains(q) ||
          r['type']!.toLowerCase().contains(q) ||
          r['jobTitle']!.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows(_searchCtrl.text.trim().toLowerCase());
    return CategoryPageScaffold(
      title: 'Industries & Roles',
      subtitle: 'Contacts grouped by type (Company vs. Individual) & job title',
      searchController: _searchCtrl,
      onSearchChanged: (_) => setState(() {}),
      recordCount: rows.length,
      hasAnyContacts: widget.contacts.isNotEmpty,
      table: DataTable(
        headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
        columns: const [
          DataColumn(
              label:
                  Text('Name', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label:
                  Text('Type', style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Job Position',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          DataColumn(
              label: Text('Status',
                  style: TextStyle(fontWeight: FontWeight.w700))),
        ],
        rows: rows
            .map((r) => DataRow(cells: [
                  DataCell(Text(r['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(r['type'] ?? '')),
                  DataCell(Text(r['jobTitle'] ?? '')),
                  DataCell(Text(r['status'] ?? '')),
                ]))
            .toList(),
      ),
    );
  }
}
