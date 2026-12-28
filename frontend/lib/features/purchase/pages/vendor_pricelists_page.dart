import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../contacts/models/contact_model.dart';
import '../../inventory/models/product_model.dart';
import '../datasource/purchase_datasource.dart';
import '../models/purchase_models.dart';

class VendorPricelistsPage extends StatefulWidget {
  final PurchaseDatasource ds;
  final List<ContactModel> vendors;
  final List<ProductModel> products;

  const VendorPricelistsPage({
    super.key,
    required this.ds,
    required this.vendors,
    required this.products,
  });

  @override
  State<VendorPricelistsPage> createState() => _VendorPricelistsPageState();
}

class _VendorPricelistsPageState extends State<VendorPricelistsPage> {
  List<VendorPricelistModel> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await widget.ds.fetchPricelists();
      if (mounted) setState(() => _rows = data);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addDialog() async {
    if (widget.vendors.isEmpty || widget.products.isEmpty) {
      AppToast.info(context, 'Add at least one Vendor and one Product first.');
      return;
    }
    int vendorId = widget.vendors.first.id!;
    int productId = widget.products.first.id!;
    final priceCtrl = TextEditingController(text: '0');
    final minQtyCtrl = TextEditingController(text: '1');
    final leadCtrl = TextEditingController(text: '1');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Add Vendor Price'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: vendorId,
                  decoration: const InputDecoration(labelText: 'Vendor'),
                  items: widget.vendors
                      .map((v) => DropdownMenuItem<int>(value: v.id!, child: Text(v.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => vendorId = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: productId,
                  decoration: const InputDecoration(labelText: 'Product'),
                  items: widget.products
                      .map((p) => DropdownMenuItem<int>(value: p.id!, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => productId = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price')),
                const SizedBox(height: 8),
                TextField(controller: minQtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Quantity')),
                const SizedBox(height: 8),
                TextField(controller: leadCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Delivery Lead Time (days)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );

    if (ok == true) {
      try {
        await widget.ds.savePricelist(VendorPricelistModel(
          vendorId: vendorId,
          productId: productId,
          price: double.tryParse(priceCtrl.text) ?? 0,
          minQuantity: double.tryParse(minQtyCtrl.text) ?? 1,
          deliveryLeadTimeDays: int.tryParse(leadCtrl.text) ?? 1,
        ));
        if (mounted) {
          AppToast.success(context, 'Vendor price saved.');
          _load();
        }
      } catch (e) {
        if (mounted) AppToast.error(context, '$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: _addDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                  elevation: 0,
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text('Vendor Pricelists', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
              const Spacer(),
              IconButton(onPressed: _load, icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark)),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _rows.isEmpty
                  ? Center(child: Text('No vendor pricelists yet. Click New to add one.', style: TextStyle(color: AppTheme.textMuted)))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Vendor')),
                          DataColumn(label: Text('Product')),
                          DataColumn(label: Text('Min Qty'), numeric: true),
                          DataColumn(label: Text('Price'), numeric: true),
                          DataColumn(label: Text('Lead Time (days)'), numeric: true),
                          DataColumn(label: Text('')),
                        ],
                        rows: _rows.map((r) {
                          return DataRow(cells: [
                            DataCell(Text(r.vendorName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(r.productName)),
                            DataCell(Text(r.minQuantity.toStringAsFixed(2))),
                            DataCell(Text('${r.price.toStringAsFixed(2)} ${r.currency}')),
                            DataCell(Text('${r.deliveryLeadTimeDays}')),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                                onPressed: r.id == null
                                    ? null
                                    : () async {
                                        await widget.ds.deletePricelist(r.id!);
                                        _load();
                                      },
                              ),
                            ),
                          ]);
                        }).toList(),
                      ),
                    ),
        ),
      ],
    );
  }
}
