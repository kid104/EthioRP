import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../models/employee_model.dart';

class EmployeesDatasource {
  static const String _base = '${ApiConfig.baseUrl}/api/employees';

  Future<List<EmployeeModel>> fetchEmployees({
    int? departmentId,
    String? company,
    String? query,
    bool archived = false,
  }) async {
    final params = <String, String>{};
    if (departmentId != null) params['departmentId'] = '$departmentId';
    if (company != null && company.isNotEmpty && company != 'All') {
      params['company'] = company;
    }
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    if (archived) {
      params['archived'] = 'true';
    }
    final uri = Uri.parse(_base).replace(queryParameters: params.isEmpty ? null : params);
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to load employees (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<EmployeeModel> createEmployee(EmployeeModel employee) async {
    final res = await http.post(
      Uri.parse(_base),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(employee.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to create employee (${res.statusCode})');
    }
    return EmployeeModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<EmployeeModel> updateEmployee(int id, EmployeeModel employee) async {
    final res = await http.put(
      Uri.parse('$_base/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(employee.toJson()),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update employee (${res.statusCode})');
    }
    return EmployeeModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> archiveEmployee(int id) async {
    final res = await http.put(Uri.parse('$_base/$id/archive'));
    if (res.statusCode != 200) {
      throw Exception('Failed to archive employee (${res.statusCode})');
    }
  }

  Future<void> restoreEmployee(int id) async {
    final res = await http.put(Uri.parse('$_base/$id/restore'));
    if (res.statusCode != 200) {
      throw Exception('Failed to restore employee (${res.statusCode})');
    }
  }

  Future<void> deleteEmployeePermanently(int id) async {
    final res = await http.delete(Uri.parse('$_base/$id'));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete employee (${res.statusCode})');
    }
  }

  Future<List<DepartmentModel>> fetchDepartments() async {
    final res = await http.get(Uri.parse('$_base/departments'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load departments (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<DepartmentModel> createDepartment(DepartmentModel dept) async {
    final res = await http.post(
      Uri.parse('$_base/departments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(dept.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to create department (${res.statusCode})');
    }
    return DepartmentModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<List<EmployeeSkillModel>> fetchSkillsInventory() async {
    final res = await http.get(Uri.parse('$_base/skills-inventory'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load skills inventory (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => EmployeeSkillModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<EmployeeSkillModel> addSkill(int employeeId, EmployeeSkillModel skill) async {
    final res = await http.post(
      Uri.parse('$_base/$employeeId/skills'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(skill.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to add skill (${res.statusCode})');
    }
    return EmployeeSkillModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteSkill(int skillId) async {
    final res = await http.delete(Uri.parse('$_base/skills/$skillId'));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete skill (${res.statusCode})');
    }
  }
}
