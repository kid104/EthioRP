import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../models/warehouse_models.dart';

class LocationsPage extends StatefulWidget {
  const LocationsPage({super.key});

  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocationsPageState extends State<LocationsPage> {
  final _ds = InventoryPhase2aDatasource();
  List<StockLocationModel> _locations = [];
  List<WarehouseModel> _warehouses = [];
  bool _loading = true;
  bool _showArchived = false;
  bool _internalOnly = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _ds.fetchLocations(archived: _showArchived, internalOnly: _internalOnly),
        _ds.fetchWarehouses(),
      ]);
      if (mounted) {
        setState(() {
          _locations = results[0] as List<StockLocationModel>;
          _warehouses = results[1] as List<WarehouseModel>;
        });
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([StockLocationModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final barcodeCtrl = TextEditingController(text: existing?.barcode ?? '');
    int? warehouseId = existing?.warehouseId ?? (_warehouses.isNotEmpty ? _warehouses.first.id : null);
    int? parentId = existing?.parentId;
    String locType = existing?.locationType ?? 'INTERNAL';
    bool saving = false;

    final saved = await showDialog<StockLocationModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text(
            existing == null ? 'New Location' : 'Edit Location',
            style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Location Name (e.g. Shelf 3) *'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int?>(
                  value: warehouseId,
                  decoration: const InputDecoration(labelText: 'Warehouse'),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('None')),
                    ..._warehouses.map((w) => DropdownMenuItem<int?>(value: w.id, child: Text('${w.shortName} — ${w.name}'))),
                  ],
                  onChanged: (v) => setModalState(() => warehouseId = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int?>(
                  value: parentId,
                  decoration: const InputDecoration(labelText: 'Parent Location'),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('None (top-level)')),
                    ..._locations
                        .where((l) => l.id != existing?.id)
                        .map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName))),
                  ],
                  onChanged: (v) => setModalState(() => parentId = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: locType,
                  decoration: const InputDecoration(labelText: 'Location Type'),
                  items: const [
                    DropdownMenuItem(value: 'INTERNAL', child: Text('Internal Location (On-hand)')),
                    DropdownMenuItem(value: 'VIEW', child: Text('View (Group / Root)')),
                    DropdownMenuItem(value: 'VENDOR', child: Text('Vendor Location')),
                    DropdownMenuItem(value: 'CUSTOMER', child: Text('Customer Location')),
                    DropdownMenuItem(value: 'INVENTORY_LOSS', child: Text('Inventory Loss')),
                    DropdownMenuItem(value: 'PRODUCTION', child: Text('Production')),
                    DropdownMenuItem(value: 'TRANSIT', child: Text('Transit')),
                  ],
                  onChanged: (v) => setModalState(() => locType = v ?? 'INTERNAL'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: barcodeCtrl,
                  decoration: const InputDecoration(labelText: 'Barcode (optional)'),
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
              onPressed: saving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) {
                        AppToast.error(ctx, 'Location name is required.');
                        return;
                      }
                      setModalState(() => saving = true);
                      try {
                        final res = await _ds.saveLocation(StockLocationModel(
                          id: existing?.id,
                          name: nameCtrl.text.trim(),
                          warehouseId: warehouseId,
                          parentId: parentId,
                          locationType: locType,
                          barcode: barcodeCtrl.text.trim().isEmpty ? null : barcodeCtrl.text.trim(),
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
      AppToast.success(context, 'Location saved.');
      setState(() {
        final idx = _locations.indexWhere((l) => l.id == saved.id);
        if (idx != -1) {
          _locations[idx] = saved;
        } else {
          _locations.insert(0, saved);
        }
      });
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
                onPressed: () => _openEditor(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text('Locations', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const Spacer(),
              FilterChip(
                label: const Text('Internal Only'),
                selected: _internalOnly,
                onSelected: (v) {
                  setState(() => _internalOnly = v);
                  _load();
                },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Archived'),
                selected: _showArchived,
                onSelected: (v) {
                  setState(() => _showArchived = v);
                  _load();
                },
              ),
              const SizedBox(width: 8),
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
              : _locations.isEmpty
                  ? Center(child: Text('No locations found.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _locations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final loc = _locations[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: AppTheme.borderLight),
                          ),
                          child: ListTile(
                            onTap: () => _openEditor(loc),
                            leading: Icon(
                              loc.locationType == 'INTERNAL'
                                  ? Icons.warehouse_rounded
                                  : Icons.folder_outlined,
                              color: AppTheme.primaryBlue,
                            ),
                            title: Text(loc.fullName, style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              'Type: ${loc.locationType}${loc.barcode != null ? ' • Barcode: ${loc.barcode}' : ''}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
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
