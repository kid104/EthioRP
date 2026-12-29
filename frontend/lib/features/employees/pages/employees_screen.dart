import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../models/employee_model.dart';
import '../utils/employee_csv_exporter.dart';
import '../service/employees_service.dart';
import '../widgets/employee_kanban_card.dart';
import 'departments_page.dart';
import 'employee_form_page.dart';
import 'skills_inventory_page.dart';

class EmployeesScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget>? trailingActions;

  const EmployeesScreen({super.key, this.onMenuPressed, this.trailingActions});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final EmployeesService _service = EmployeesService();
  final TextEditingController _searchCtrl = TextEditingController();

  int _activeTab =
      0; // 0 = Employees, 1 = Departments, 2 = Reporting (Skills Inventory)
  int _viewMode = 0; // 0 = Kanban, 1 = List
  int _currentPage = 0;
  static const int _pageSize = 40;

  bool _loading = true;
  String? _selectedCompany = 'All';
  int? _selectedDepartmentId;
  int _totalEmployees = 0;
  bool _showSidebar = true;
  bool _showArchived = false;

  List<EmployeeModel> _employees = [];
  List<DepartmentModel> _departments = [];
  List<EmployeeSkillModel> _skillsInventory = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _service.listEmployees(
          departmentId: _selectedDepartmentId,
          company: _selectedCompany,
          query: _searchCtrl.text,
          archived: _showArchived,
        ),
        _service.listDepartments(),
        _service.listSkillsInventory(),
      ]);
      if (!mounted) return;
      setState(() {
        _employees = results[0] as List<EmployeeModel>;
        _departments = results[1] as List<DepartmentModel>;
        if (_selectedDepartmentId == null && _searchCtrl.text.trim().isEmpty) {
          _totalEmployees = _employees.length;
        }
        _skillsInventory = results[2] as List<EmployeeSkillModel>;
        _currentPage = 0;
      });
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load employees: $err')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> get _companies {
    final set = <String>{'All'};
    for (final e in _employees) {
      if (e.companyName.isNotEmpty) set.add(e.companyName);
    }
    return set.toList();
  }

  int get _totalPages =>
      _employees.isEmpty ? 1 : ((_employees.length - 1) ~/ _pageSize) + 1;

  List<EmployeeModel> get _pagedEmployees {
    if (_employees.isEmpty) return const [];
    final safe = _currentPage.clamp(0, _totalPages - 1);
    final start = safe * _pageSize;
    final end = (start + _pageSize).clamp(0, _employees.length);
    return start >= end ? const [] : _employees.sublist(start, end);
  }

  String get _pageRangeLabel {
    if (_employees.isEmpty) return '0 / 0';
    final safe = _currentPage.clamp(0, _totalPages - 1);
    final start = safe * _pageSize + 1;
    final end = ((safe + 1) * _pageSize).clamp(1, _employees.length);
    return '$start-$end / ${_employees.length}';
  }

  Future<void> _openForm([EmployeeModel? employee]) async {
    final res = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => EmployeeFormPage(
          initialEmployee: employee,
          departments: _departments,
          service: _service,
        ),
      ),
    );
    if (res == null) return;
    final removedId = res['removedId'] as int?;
    final saved = res['saved'] as EmployeeModel?;
    setState(() {
      if (removedId != null) {
        _employees.removeWhere((e) => e.id == removedId);
        if (_totalEmployees > 0) _totalEmployees--;
      } else if (saved != null) {
        final idx = _employees.indexWhere((e) => e.id == saved.id);
        if (idx != -1) {
          _employees[idx] = saved;
        } else {
          _employees.insert(0, saved);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.badge_rounded,
          moduleTitle: 'Employees',
          tabs: const ['Employees', 'Departments', 'Reporting'],
          activeTabIndex: _activeTab,
          onAppsPressed: widget.onMenuPressed,
          trailingActions: [
            IconButton(
              tooltip: 'Reload',
              onPressed: _loadAll,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: AppTheme.textOnPrimary,
              ),
            ),
            const SizedBox(width: 4),
            ...?widget.trailingActions,
          ],
          onTabSelected: (index) async {
            if (index == 2) {
              final choice = await showMenu<String>(
                context: context,
                position: const RelativeRect.fromLTRB(450, 52, 500, 0),
                items: const [
                  PopupMenuItem<String>(
                    enabled: false,
                    child: Text(
                      'Skills',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'skills_inventory',
                    child: Text('Skills Inventory'),
                  ),
                ],
              );
              if (choice == 'skills_inventory' && mounted) {
                setState(() => _activeTab = 2);
              }
            } else {
              setState(() => _activeTab = index);
            }
          },
        ),
        Expanded(
          child: _activeTab == 0
              ? _buildEmployeesView()
              : _activeTab == 1
              ? DepartmentsPage(
                  departments: _departments,
                  service: _service,
                  onRefresh: _loadAll,
                )
              : SkillsInventoryPage(
                  skills: _skillsInventory,
                  loading: _loading,
                ),
        ),
      ],
    );
  }

  Widget _buildEmployeesView() {
    return Column(
      children: [
        // Control bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: _showSidebar ? 'Hide sidebar' : 'Show sidebar',
                icon: Icon(
                  _showSidebar ? Icons.menu_open_rounded : Icons.menu_rounded,
                  color: AppTheme.textDark,
                ),
                onPressed: () => setState(() => _showSidebar = !_showSidebar),
              ),
              ElevatedButton(
                onPressed: () => _openForm(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text(
                'Employees',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: AppTheme.borderLight),
                ),
                icon: Icon(Icons.settings_rounded, size: 18, color: AppTheme.textDark),
                onSelected: (value) {
                  if (value == 'export') {
                    EmployeeCsvExporter.export(
                      context,
                      _employees,
                      isArchivedView: _showArchived,
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem<String>(
                    value: 'export',
                    child: Row(
                      children: [
                        Icon(Icons.download_rounded, size: 18, color: AppTheme.textDark),
                        const SizedBox(width: 10),
                        Text(
                          'Export All',
                          style: TextStyle(fontSize: 13.5, color: AppTheme.textDark),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (_) => _loadAll(),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilterChip(
                label: Text(
                  _showArchived ? 'Archived' : 'Active',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _showArchived
                        ? AppTheme.primaryBlue
                        : AppTheme.textDark,
                  ),
                ),
                selected: _showArchived,
                onSelected: (v) {
                  setState(() => _showArchived = v);
                  _loadAll();
                },
                selectedColor: AppTheme.primaryBlueLight,
                checkmarkColor: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 12),
              Text(
                _pageRangeLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textMuted,
                ),
              ),
              IconButton(
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage--)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                onPressed: _currentPage + 1 < _totalPages
                    ? () => setState(() => _currentPage++)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
              ToggleButtons(
                isSelected: [_viewMode == 0, _viewMode == 1],
                onPressed: (i) => setState(() => _viewMode = i),
                borderRadius: BorderRadius.circular(8),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
                children: const [
                  Icon(Icons.view_module_outlined, size: 18),
                  Icon(Icons.view_list_outlined, size: 18),
                ],
              ),
            ],
          ),
        ),
        // Body: Left filter panel + Kanban/List
        // Body: Left filter panel + Kanban/List
        Expanded(
          child: Row(
            children: [
              if (_showSidebar)
                Container(
                  width: 220,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border(
                      right: BorderSide(color: AppTheme.borderLight),
                    ),
                  ),
                  child: ListView(
                    children: [
                      Text(
                        'COMPANY',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ..._companies.map(
                        (c) => _filterTile(
                          label: c,
                          selected: _selectedCompany == c,
                          onTap: () {
                            setState(() => _selectedCompany = c);
                            _loadAll();
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'DEPARTMENT',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _filterTile(
                        label: 'All',
                        count: _totalEmployees,
                        selected: _selectedDepartmentId == null,
                        onTap: () {
                          setState(() => _selectedDepartmentId = null);
                          _loadAll();
                        },
                      ),
                      ..._departments.map(
                        (d) => _filterTile(
                          label: d.name,
                          count: d.employeeCount,
                          selected: _selectedDepartmentId == d.id,
                          onTap: () {
                            setState(() => _selectedDepartmentId = d.id);
                            _loadAll();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _viewMode == 0
                    ? _buildKanban()
                    : _buildList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterTile({
    required String label,
    int? count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlueLight : AppTheme.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppTheme.primaryBlue : AppTheme.textDark,
                ),
              ),
            ),
            if (count != null)
              Text(
                '$count',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildKanban() {
    final items = _pagedEmployees;
    if (items.isEmpty) return const Center(child: Text('No employees found.'));
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 380,
        mainAxisExtent: 182,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => EmployeeKanbanCard(
        employee: items[i],
        onTap: () => _openForm(items[i]),
      ),
    );
  }

  Widget _buildList() {
    final items = _pagedEmployees;
    if (items.isEmpty) return const Center(child: Text('No employees found.'));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Work Phone')),
            DataColumn(label: Text('Work Email')),
            DataColumn(label: Text('Department')),
            DataColumn(label: Text('Job Title')),
            DataColumn(label: Text('Company')),
          ],
          rows: items.map((e) {
            return DataRow(
              onSelectChanged: (_) => _openForm(e),
              cells: [
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      EmployeeAvatar(
                        name: e.name,
                        avatarUrl: e.avatarUrl,
                        avatarColorHex: e.avatarColor,
                        width: 30,
                        height: 30,
                        borderRadius: BorderRadius.circular(15),
                        fontSize: 11,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        e.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                DataCell(Text(e.workPhone ?? '-')),
                DataCell(Text(e.workEmail ?? '-')),
                DataCell(Text(e.departmentName ?? '-')),
                DataCell(Text(e.jobTitle ?? '-')),
                DataCell(Text(e.companyName)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
