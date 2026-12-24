import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../shared/widgets/app_toast.dart';
import '../models/product_model.dart';

class ProductCsvExporter {
  static Future<void> export(
    BuildContext context,
    List<ProductModel> products, {
    required bool isArchivedView,
  }) async {
    if (products.isEmpty) {
      AppToast.error(context, 'No products to export.');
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
      'Name,Internal Reference,Product Type,Category,Sales Price,Cost Price,Quantity On Hand,Track Inventory,Tracking Method,Can Sell,Can Purchase,Invoicing Policy,Sales Taxes,Purchase Taxes,Company,Variant Count,Favorite,Status,Internal Notes',
    );
    for (final p in products) {
      buffer.writeln([
        escapeCsv(p.name),
        escapeCsv(p.internalRef),
        escapeCsv(p.productType),
        escapeCsv(p.category),
        p.salesPrice.toStringAsFixed(2),
        p.costPrice.toStringAsFixed(2),
        p.quantityOnHand.toStringAsFixed(2),
        p.trackInventory ? 'Yes' : 'No',
        escapeCsv(p.trackingMethod),
        p.canSell ? 'Yes' : 'No',
        p.canPurchase ? 'Yes' : 'No',
        escapeCsv(p.invoicingPolicy),
        escapeCsv(p.salesTaxes),
        escapeCsv(p.purchaseTaxes),
        escapeCsv(p.companyName),
        p.variantCount.toString(),
        p.favorite ? 'Yes' : 'No',
        p.active ? 'Active' : 'Archived',
        escapeCsv(p.internalNotes),
      ].join(','));
    }

    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    final fileName = isArchivedView
        ? 'ethiorp_archived_products.csv'
        : 'ethiorp_products.csv';

    try {
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'Export Products as CSV',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: bytes,
      );
      if (!context.mounted) return;
      if (savedPath != null || bytes.isNotEmpty) {
        AppToast.success(
          context,
          'Exported ${products.length} product(s) to CSV.',
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      AppToast.error(context, 'Export failed: $e');
    }
  }
}
