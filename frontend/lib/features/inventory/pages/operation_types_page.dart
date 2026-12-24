import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';
import '../models/warehouse_models.dart';

class OperationTypesPage extends StatefulWidget {
  const OperationTypesPage({super.key});

  @override
  State<OperationTypesPage> createState() => _OperationTypesPageState();
}

class _OperationTypesPageState extends State<OperationTypesPage> {
  final _ds = InventoryPhase2bDatasource();
  final _p2a = InventoryPhase2aDatasource();
  List<OperationTypeModel> _types = [];
  List<WarehouseModel> _warehouses = [];
  List<StockLocationModel> _locations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await Future.wait([
        _ds.fetchOperationTypes(),
        _p2a.fetchWarehouses(),
        _p2a.fetchLocations(),
      ]);
      if (mounted) {
        setState(() {
          _types = res[0] as List<OperationTypeModel>;
          _warehouses = res[1] as List<WarehouseModel>;
          _locations = res[2] as List<StockLocationModel>;
        });
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([OperationTypeModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final prefixCtrl = TextEditingController(text: existing?.sequencePrefix ?? 'WH/IN');
    String code = existing?.code ?? 'INCOMING';
    String backorder = existing?.backorderPolicy ?? 'ASK';
    int? warehouseId = existing?.warehouseId ?? (_warehouses.isNotEmpty ? _warehouses.first.id : null);
    int? srcId = existing?.defaultSourceLocationId;
    int? dstId = existing?.defaultDestinationLocationId;
    bool saving = false;

    final saved = await showDialog<OperationTypeModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text(existing == null ? 'New Operation Type' : 'Edit Operation Type', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name (e.g. Receipts) *')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: code,
                    decoration: const InputDecoration(labelText: 'Type of Operation'),
                    items: const [
                      DropdownMenuItem(value: 'INCOMING', child: Text('Receipt (Incoming)')),
                      DropdownMenuItem(value: 'OUTGOING', child: Text('Delivery (Outgoing)')),
                      DropdownMenuItem(value: 'INTERNAL', child: Text('Internal Transfer')),
                      DropdownMenuItem(value: 'MANUFACTURING', child: Text('Manufacturing')),
                    ],
                    onChanged: (v) => setModalState(() => code = v ?? 'INCOMING'),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: prefixCtrl, decoration: const InputDecoration(labelText: 'Reference Prefix (e.g. WH/IN) *')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    value: warehouseId,
                    decoration: const InputDecoration(labelText: 'Warehouse'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('None')),
                      ..._warehouses.map((w) => DropdownMenuItem<int?>(value: w.id, child: Text(w.name))),
                    ],
                    onChanged: (v) => setModalState(() => warehouseId = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    value: srcId,
                    decoration: const InputDecoration(labelText: 'Default Source Location'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('None')),
                      ..._locations.map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName))),
                    ],
                    onChanged: (v) => setModalState(() => srcId = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    value: dstId,
                    decoration: const InputDecoration(labelText: 'Default Destination Location'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('None')),
                      ..._locations.map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName))),
                    ],
                    onChanged: (v) => setModalState(() => dstId = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: backorder,
                    decoration: const InputDecoration(labelText: 'Create Backorder'),
                    items: const [
                      DropdownMenuItem(value: 'ASK', child: Text('Ask')),
                      DropdownMenuItem(value: 'ALWAYS', child: Text('Always')),
                      DropdownMenuItem(value: 'NEVER', child: Text('Never')),
                    ],
                    onChanged: (v) => setModalState(() => backorder = v ?? 'ASK'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: saving ? null : () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: saving ? AppTheme.primaryBlueDark : AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary),
              onPressed: saving ? null : () async {
                if (nameCtrl.text.trim().isEmpty) return;
                setModalState(() => saving = true);
                try {
                  final res = await _ds.saveOperationType(OperationTypeModel(
                    id: existing?.id,
                    name: nameCtrl.text.trim(),
                    code: code,
                    sequencePrefix: prefixCtrl.text.trim(),
                    warehouseId: warehouseId,
                    defaultSourceLocationId: srcId,
                    defaultDestinationLocationId: dstId,
                    backorderPolicy: backorder,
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
      AppToast.success(context, 'Operation type saved.');
      setState(() {
        final idx = _types.indexWhere((t) => t.id == saved.id);
        if (idx != -1) _types[idx] = saved; else _types.insert(0, saved);
      });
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
              ElevatedButton(onPressed: () => _openEditor(), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary), child: const Text('New')),
              const SizedBox(width: 12),
              Text('Operation Types', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const Spacer(),
              IconButton(tooltip: 'Reload', icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark), onPressed: _load),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _types.isEmpty
                  ? Center(child: Text('No operation types yet. Click New to add Receipts or Delivery Orders.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _types.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final ot = _types[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: AppTheme.borderLight)),
                          child: ListTile(
                            onTap: () => _openEditor(ot),
                            title: Text(ot.name, style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text('${ot.code} • Prefix: ${ot.sequencePrefix} • Backorder: ${ot.backorderPolicy}', style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5)),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
