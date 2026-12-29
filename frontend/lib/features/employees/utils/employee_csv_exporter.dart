import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/app_toast.dart';
import '../models/employee_model.dart';

class EmployeeCsvExporter {
  static Future<void> export(
    BuildContext context,
    List<EmployeeModel> employees, {
    required bool isArchivedView,
  }) async {
    if (employees.isEmpty) {
      AppToast.error(context, 'No employees to export.');
      return;
    }

    String escapeCsv(String? value) {
      final v = (value ?? '').replaceAll('"', '""');
      if (v.contains(',') ||
          v.contains('"') ||
          v.contains('\n') ||
          v.contains('\r')) {
        return '"$v"';
      }
      return v;
    }

    final buffer = StringBuffer();
    buffer.writeln(
      'Name,Job Title,Department,Manager,Work Email,Work Phone,Mobile Phone,Company,Work Location,Contract Start,Contract End,Private Email,Private Phone,Home Address,Birthday,Gender,Identification No,Emergency Contact,Emergency Phone,Tags,Status',
    );
    for (final e in employees) {
      buffer.writeln([
        escapeCsv(e.name),
        escapeCsv(e.jobTitle),
        escapeCsv(e.departmentName),
        escapeCsv(e.managerName),
        escapeCsv(e.workEmail),
        escapeCsv(e.workPhone),
        escapeCsv(e.mobilePhone),
        escapeCsv(e.companyName),
        escapeCsv(e.workLocation),
        escapeCsv(e.contractStartDate),
        escapeCsv(e.contractEndDate),
        escapeCsv(e.privateEmail),
        escapeCsv(e.privatePhone),
        escapeCsv(e.homeAddress),
        escapeCsv(e.birthday),
        escapeCsv(e.gender),
        escapeCsv(e.identificationNo),
        escapeCsv(e.emergencyContact),
        escapeCsv(e.emergencyPhone),
        escapeCsv(e.tags.join('; ')),
        e.active ? 'Active' : 'Archived',
      ].join(','));
    }

    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    final fileName = isArchivedView
        ? 'ethiorp_archived_employees.csv'
        : 'ethiorp_employees.csv';

    try {
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'Export Employees as CSV',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: bytes,
      );
      if (!context.mounted) return;
      if (savedPath != null || bytes.isNotEmpty) {
        AppToast.success(
          context,
          'Exported ${employees.length} employee(s) to CSV.',
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      AppToast.error(context, 'Export failed: $e');
    }
  }
}
