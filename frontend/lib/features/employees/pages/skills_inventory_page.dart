import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/employee_model.dart';

class SkillsInventoryPage extends StatelessWidget {
  final List<EmployeeSkillModel> skills;
  final bool loading;

  const SkillsInventoryPage({
    super.key,
    required this.skills,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (skills.isEmpty) {
      return const Center(
        child: Text('No skills recorded yet. Open an employee and add skills under the Skills tab.'),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Employee')),
              DataColumn(label: Text('Department')),
              DataColumn(label: Text('Skill Type')),
              DataColumn(label: Text('Skill')),
              DataColumn(label: Text('Level')),
              DataColumn(label: Text('Progress')),
            ],
            rows: skills.map((s) {
              return DataRow(cells: [
                DataCell(Text(s.employeeName, style: const TextStyle(fontWeight: FontWeight.w600))),
                DataCell(Text(s.departmentName ?? '-')),
                DataCell(Text(s.skillType)),
                DataCell(Text(s.skillName)),
                DataCell(Text(s.levelName)),
                DataCell(SizedBox(
                  width: 140,
                  child: Row(
                    children: [
                      Expanded(child: LinearProgressIndicator(value: s.levelProgress / 100)),
                      const SizedBox(width: 8),
                      Text('${s.levelProgress}%', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                )),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
