import '../datasource/employees_datasource.dart';
import '../models/employee_model.dart';

class EmployeesService {
  final EmployeesDatasource _ds = EmployeesDatasource();

  Future<List<EmployeeModel>> listEmployees({
    int? departmentId,
    String? company,
    String? query,
  }) =>
      _ds.fetchEmployees(
        departmentId: departmentId,
        company: company,
        query: query,
      );

  Future<EmployeeModel> saveEmployee(EmployeeModel employee) =>
      employee.id == null
          ? _ds.createEmployee(employee)
          : _ds.updateEmployee(employee.id!, employee);

  Future<void> archiveEmployee(int id) => _ds.archiveEmployee(id);

  Future<List<DepartmentModel>> listDepartments() => _ds.fetchDepartments();

  Future<DepartmentModel> createDepartment(DepartmentModel dept) =>
      _ds.createDepartment(dept);

  Future<List<EmployeeSkillModel>> listSkillsInventory() =>
      _ds.fetchSkillsInventory();

  Future<EmployeeSkillModel> addSkill(int employeeId, EmployeeSkillModel skill) =>
      _ds.addSkill(employeeId, skill);

  Future<void> deleteSkill(int skillId) => _ds.deleteSkill(skillId);
}
