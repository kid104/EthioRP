import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/employee_model.dart';
import '../service/employees_service.dart';

class DepartmentsPage extends StatelessWidget {
  final List<DepartmentModel> departments;
  final EmployeesService service;
  final VoidCallback onRefresh;

  const DepartmentsPage({
    super.key,
    required this.departments,
    required this.service,
    required this.onRefresh,
  });

  Future<void> _createDepartment(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final companyCtrl = TextEditingController(text: 'EthioRP');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Department'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Department Name')),
            const SizedBox(height: 8),
            TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      await service.createDepartment(DepartmentModel(
        name: nameCtrl.text.trim(),
        companyName: companyCtrl.text.trim().isEmpty ? 'EthioRP' : companyCtrl.text.trim(),
      ));
      onRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ElevatedButton(
                onPressed: () => _createDepartment(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              const Text(
                'Departments',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: departments.isEmpty
                ? const Center(child: Text('No departments yet. Click New to add one.'))
                : Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: departments.map((d) {
                      return Container(
                        width: 280,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              d.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                            ),
                            const SizedBox(height: 4),
                            Text(d.companyName, style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted)),
                            if ((d.managerName ?? '').isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text('Manager: ${d.managerName}', style: const TextStyle(fontSize: 12.5)),
                            ],
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlueLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${d.employeeCount} Employees',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
