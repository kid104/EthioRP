import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../models/warehouse_models.dart';

class WarehousesPage extends StatefulWidget {
  const WarehousesPage({super.key});

  @override
  State<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends State<WarehousesPage> {
  final _ds = InventoryPhase2aDatasource();
  List<WarehouseModel> _warehouses = [];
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
      final rows = await _ds.fetchWarehouses(archived: _showArchived);
      if (mounted) setState(() => _warehouses = rows);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEditor([WarehouseModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final shortCtrl = TextEditingController(text: existing?.shortName ?? '');
    final compCtrl = TextEditingController(text: existing?.companyName ?? 'EthioRP');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');
    bool saving = false;

    final saved = await showDialog<WarehouseModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text(
            existing == null ? 'New Warehouse' : 'Edit Warehouse',
            style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Warehouse Name *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: shortCtrl,
                  decoration: const InputDecoration(labelText: 'Short Name (e.g. WH) *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: compCtrl,
                  decoration: const InputDecoration(labelText: 'Company'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addrCtrl,
                  decoration: const InputDecoration(labelText: 'Address'),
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
                      if (nameCtrl.text.trim().isEmpty || shortCtrl.text.trim().isEmpty) {
                        AppToast.error(ctx, 'Name and Short Name are required.');
                        return;
                      }
                      setModalState(() => saving = true);
                      try {
                        final res = await _ds.saveWarehouse(WarehouseModel(
                          id: existing?.id,
                          name: nameCtrl.text.trim(),
                          shortName: shortCtrl.text.trim().toUpperCase(),
                          companyName: compCtrl.text.trim(),
                          address: addrCtrl.text.trim(),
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
      AppToast.success(context, 'Warehouse saved.');
      setState(() {
        final idx = _warehouses.indexWhere((w) => w.id == saved.id);
        if (idx != -1) {
          _warehouses[idx] = saved;
        } else {
          _warehouses.insert(0, saved);
        }
      });
    }
  }

  Future<void> _toggleArchive(WarehouseModel w) async {
    if (w.id == null) return;
    try {
      await _ds.setWarehouseActive(w.id!, !w.active);
      if (!mounted) return;
      AppToast.info(context, w.active ? 'Warehouse archived.' : 'Warehouse restored.');
      setState(() => _warehouses.removeWhere((row) => row.id == w.id));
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
              Text('Warehouses', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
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
              : _warehouses.isEmpty
                  ? Center(child: Text('No warehouses found.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _warehouses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final w = _warehouses[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: AppTheme.borderLight),
                          ),
                          child: ListTile(
                            onTap: () => _openEditor(w),
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.primaryBlueLight,
                              child: Text(w.shortName, style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 11, fontWeight: FontWeight.w700)),
                            ),
                            title: Text(w.name, style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              '${w.companyName}${w.address != null && w.address!.isNotEmpty ? ' • ${w.address}' : ''}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                            trailing: TextButton.icon(
                              onPressed: () => _toggleArchive(w),
                              icon: Icon(w.active ? Icons.archive_outlined : Icons.unarchive_outlined, size: 18),
                              label: Text(w.active ? 'Archive' : 'Restore'),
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
