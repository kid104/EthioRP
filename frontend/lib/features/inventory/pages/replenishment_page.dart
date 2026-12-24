import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../datasource/inventory_phase2c_datasource.dart';
import '../models/product_model.dart';
import '../models/replenishment_model.dart';
import '../models/warehouse_models.dart';
import '../service/inventory_service.dart';

class ReplenishmentPage extends StatefulWidget {
  const ReplenishmentPage({super.key});

  @override
  State<ReplenishmentPage> createState() => _ReplenishmentPageState();
}

class _ReplenishmentPageState extends State<ReplenishmentPage> {
  final _ds = InventoryPhase2cDatasource();
  final _p2a = InventoryPhase2aDatasource();
  final _productSvc = InventoryService();

  List<ReorderingRuleModel> _rules = [];
  List<ProductModel> _products = [];
  List<StockLocationModel> _locations = [];
  bool _loading = true;
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _ds.fetchRules(archived: _showArchived),
        _productSvc.listProducts(),
        _p2a.fetchLocations(internalOnly: true),
      ]);
      if (mounted) {
        setState(() {
          _rules = results[0] as List<ReorderingRuleModel>;
          _products = (results[1] as List<ProductModel>)
              .where((p) => p.productType == 'GOODS' && p.trackInventory)
              .toList();
          _locations = results[2] as List<StockLocationModel>;
        });
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([ReorderingRuleModel? existing]) async {
    int? productId = existing?.productId ?? (_products.isNotEmpty ? _products.first.id : null);
    int? locationId = existing?.locationId;
    final minCtrl = TextEditingController(text: (existing?.minQty ?? 0).toStringAsFixed(0));
    final maxCtrl = TextEditingController(text: (existing?.maxQty ?? 10).toStringAsFixed(0));
    final multCtrl = TextEditingController(text: (existing?.multipleQty ?? 1).toStringAsFixed(0));
    final vendorCtrl = TextEditingController(text: existing?.preferredVendor ?? '');
    final priceCtrl = TextEditingController(text: existing?.vendorPrice?.toStringAsFixed(2) ?? '');
    String route = existing?.route ?? 'BUY';
    String triggerMode = existing?.triggerMode ?? 'MANUAL';
    bool saving = false;

    final saved = await showDialog<ReorderingRuleModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text(
            existing == null ? 'New Reordering Rule' : 'Edit Reordering Rule',
            style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int?>(
                    value: productId,
                    decoration: const InputDecoration(labelText: 'Product *'),
                    items: _products
                        .map((p) => DropdownMenuItem<int?>(value: p.id, child: Text(p.name)))
                        .toList(),
                    onChanged: existing != null ? null : (v) => setModalState(() => productId = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    value: locationId,
                    decoration: const InputDecoration(labelText: 'Location (optional)'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('All Internal Locations')),
                      ..._locations.map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName))),
                    ],
                    onChanged: (v) => setModalState(() => locationId = v),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Min Qty'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Max Qty'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: multCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Multiple'))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: route,
                          decoration: const InputDecoration(labelText: 'Route'),
                          items: const [
                            DropdownMenuItem(value: 'BUY', child: Text('Buy')),
                            DropdownMenuItem(value: 'MANUFACTURE', child: Text('Manufacture')),
                          ],
                          onChanged: (v) => setModalState(() => route = v ?? 'BUY'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: triggerMode,
                          decoration: const InputDecoration(labelText: 'Trigger'),
                          items: const [
                            DropdownMenuItem(value: 'MANUAL', child: Text('Manual')),
                            DropdownMenuItem(value: 'AUTO', child: Text('Auto')),
                          ],
                          onChanged: (v) => setModalState(() => triggerMode = v ?? 'MANUAL'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: vendorCtrl, decoration: const InputDecoration(labelText: 'Preferred Vendor'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: priceCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Vendor Price'))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: saving ? AppTheme.primaryBlueDark : AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary),
              onPressed: saving || productId == null
                  ? null
                  : () async {
                      setModalState(() => saving = true);
                      try {
                        final res = await _ds.saveRule(ReorderingRuleModel(
                          id: existing?.id,
                          productId: productId!,
                          locationId: locationId,
                          minQty: double.tryParse(minCtrl.text.trim()) ?? 0,
                          maxQty: double.tryParse(maxCtrl.text.trim()) ?? 0,
                          multipleQty: double.tryParse(multCtrl.text.trim()) ?? 1,
                          route: route,
                          preferredVendor: vendorCtrl.text.trim().isEmpty ? null : vendorCtrl.text.trim(),
                          vendorPrice: double.tryParse(priceCtrl.text.trim()),
                          triggerMode: triggerMode,
                          active: existing?.active ?? true,
                        ));
                        if (ctx.mounted) Navigator.pop(ctx, res);
                      } catch (e) {
                        if (ctx.mounted) AppToast.error(ctx, '$e');
                        setModalState(() => saving = false);
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (saved != null && mounted) {
      AppToast.success(context, 'Reordering rule saved.');
      setState(() {
        final idx = _rules.indexWhere((r) => r.id == saved.id);
        if (idx != -1) _rules[idx] = saved; else _rules.insert(0, saved);
      });
    }
  }

  Future<void> _order(ReorderingRuleModel r) async {
    if (r.id == null) return;
    try {
      final transfer = await _ds.orderReplenishment(r.id!);
      if (!mounted) return;
      AppToast.success(context, 'Created receipt ${transfer['reference']} for ${r.productName}.');
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: AppTheme.surface, border: Border(bottom: BorderSide(color: AppTheme.borderLight))),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: _products.isEmpty ? null : () => _openEditor(),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text('Replenishment & Reordering Rules', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const Spacer(),
              FilterChip(
                label: const Text('Archived'),
                selected: _showArchived,
                onSelected: (v) {
                  setState(() => _showArchived = v);
                  _load();
                },
              ),
              const SizedBox(width: 8),
              IconButton(tooltip: 'Reload', icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark), onPressed: _load),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _rules.isEmpty
                  ? Center(child: Text('No reordering rules yet. Click New to configure replenishment.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _rules.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final r = _rules[i];
                        final needsOrder = r.toOrderQty > 0;
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: AppTheme.borderLight)),
                          child: ListTile(
                            onTap: () => _openEditor(r),
                            title: Text(r.productName, style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              '${r.locationFullName ?? 'All Internal'} • On hand: ${r.onHandQty.toStringAsFixed(0)} • Min: ${r.minQty.toStringAsFixed(0)} / Max: ${r.maxQty.toStringAsFixed(0)} (×${r.multipleQty.toStringAsFixed(0)}) • ${r.route} (${r.triggerMode})',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (needsOrder)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: Text('To order: ${r.toOrderQty.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.warning, fontWeight: FontWeight.w700)),
                                  ),
                                ElevatedButton(
                                  onPressed: () => _order(r),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary),
                                  child: const Text('Order'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
