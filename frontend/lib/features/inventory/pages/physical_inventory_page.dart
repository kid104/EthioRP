import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../models/warehouse_models.dart';

class PhysicalInventoryPage extends StatefulWidget {
  const PhysicalInventoryPage({super.key});

  @override
  State<PhysicalInventoryPage> createState() => _PhysicalInventoryPageState();
}

class _PhysicalInventoryPageState extends State<PhysicalInventoryPage> {
  final _ds = InventoryPhase2aDatasource();
  List<StockQuantModel> _quants = [];
  List<StockLocationModel> _internalLocations = [];
  bool _loading = true;
  int? _filterLocationId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _ds.fetchPhysicalInventory(locationId: _filterLocationId),
        _ds.fetchLocations(internalOnly: true),
      ]);
      if (mounted) {
        setState(() {
          _quants = results[0] as List<StockQuantModel>;
          _internalLocations = results[1] as List<StockLocationModel>;
        });
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _relocate(StockQuantModel quant) async {
    int? destId = _internalLocations
        .where((l) => l.id != quant.locationId)
        .map((l) => l.id)
        .firstOrNull;
    final qtyCtrl = TextEditingController(text: quant.quantity.toStringAsFixed(2));
    final reasonCtrl = TextEditingController(text: 'Update stock location');
    bool saving = false;

    final updated = await showDialog<StockQuantModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text('Relocate ${quant.productName}', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('From: ${quant.locationFullName}', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  value: destId,
                  decoration: const InputDecoration(labelText: 'To Location *'),
                  items: _internalLocations
                      .where((l) => l.id != quant.locationId)
                      .map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName)))
                      .toList(),
                  onChanged: (v) => setModalState(() => destId = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Quantity to Move'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: 'Reason'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: saving ? AppTheme.primaryBlueDark : AppTheme.primaryBlue,
                foregroundColor: AppTheme.textOnPrimary,
              ),
              onPressed: saving || destId == null
                  ? null
                  : () async {
                      final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                      setModalState(() => saving = true);
                      try {
                        final res = await _ds.relocateStock(
                          quantId: quant.id,
                          destinationLocationId: destId!,
                          quantity: qty,
                          reason: reasonCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx, res);
                      } catch (e) {
                        if (ctx.mounted) AppToast.error(ctx, '$e');
                        setModalState(() => saving = false);
                      }
                    },
              child: Text(saving ? 'Relocating...' : 'Confirm'),
            ),
          ],
        ),
      ),
    );

    if (updated != null && mounted) {
      AppToast.success(context, 'Stock relocated to ${updated.locationFullName}.');
      _load();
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
              Text('Physical Inventory', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const SizedBox(width: 20),
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<int?>(
                  value: _filterLocationId,
                  isDense: true,
                  decoration: const InputDecoration(
                    labelText: 'Filter by Location',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('All Internal Locations')),
                    ..._internalLocations.map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName))),
                  ],
                  onChanged: (v) {
                    setState(() => _filterLocationId = v);
                    _load();
                  },
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Reload',
                icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark),
                onPressed: _load,
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _quants.isEmpty
                  ? Center(
                      child: Text(
                        'No tracked stock records found. Untracked products are hidden here.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _quants.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final q = _quants[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: AppTheme.borderLight),
                          ),
                          child: ListTile(
                            title: Text(q.productName, style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              '${q.locationFullName}${q.lotNumber != null ? ' • Lot/Serial: ${q.lotNumber}' : ''}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'On hand: ${q.quantity.toStringAsFixed(2)}',
                                  style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: _internalLocations.length < 2 ? null : () => _relocate(q),
                                  icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                                  label: const Text('Relocate'),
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
