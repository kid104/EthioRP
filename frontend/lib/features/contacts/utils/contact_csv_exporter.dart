import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/contact_model.dart';

class ContactCsvExporter {
  static Future<void> export(
    BuildContext context,
    List<ContactModel> contacts, {
    required bool isArchivedView,
  }) async {
    if (contacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No contacts to export.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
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
      'Name,Type,Email,Phone,Mobile,Website,Job Title,TIN,Street,City,Region,Country,Is Customer,Is Supplier,Status,Notes',
    );
    for (final c in contacts) {
      buffer.writeln([
        escapeCsv(c.name),
        escapeCsv(c.contactType),
        escapeCsv(c.email),
        escapeCsv(c.phone),
        escapeCsv(c.mobile),
        escapeCsv(c.website),
        escapeCsv(c.jobTitle),
        escapeCsv(c.tinNumber),
        escapeCsv(c.street),
        escapeCsv(c.city),
        escapeCsv(c.region),
        escapeCsv(c.country),
        c.isCustomer ? 'Yes' : 'No',
        c.isSupplier ? 'Yes' : 'No',
        c.active ? 'Active' : 'Archived',
        escapeCsv(c.notes),
      ].join(','));
    }

    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    final fileName = isArchivedView
        ? 'ethiorp_archived_contacts.csv'
        : 'ethiorp_contacts.csv';

    try {
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'Export Contacts as CSV',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: bytes,
      );
      if (!context.mounted) return;
      if (savedPath != null || bytes.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported ${contacts.length} contact(s) to CSV.'),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }
}
