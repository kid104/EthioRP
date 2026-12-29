import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';

class TransfersPage extends StatefulWidget {
  final int? initialOperationTypeId;
  const TransfersPage({super.key, this.initialOperationTypeId});

  @override
  State<TransfersPage> createState() => _TransfersPageState();
}

class _TransfersPageState extends State<TransfersPage> {
  final _ds = InventoryPhase2bDatasource();
  List<StockTransferModel> _transfers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await _ds.fetchTransfers(operationTypeId: widget.initialOperationTypeId);
      if (mounted) setState(() => _transfers = rows);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _validate(StockTransferModel t, {bool? createBackorder}) async {
    if (t.id == null) return;
    try {
      final res = await _ds.validateTransfer(t.id!, createBackorder: createBackorder);
      if (!mounted) return;
      if (res['needsBackorderConfirmation'] == true) {
        final choice = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.surface,
            title: Text('Create Backorder?', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700)),
            content: Text('You processed less than the initial demand. Create a backorder for the remaining units?', style: TextStyle(color: AppTheme.textMuted)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No Backorder')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Create Backorder'),
              ),
            ],
          ),
        );
        if (choice != null) {
          await _validate(t, createBackorder: choice);
        }
        return;
      }
      final updated = StockTransferModel.fromJson(res['validated'] as Map<String, dynamic>);
      setState(() {
        final idx = _transfers.indexWhere((x) => x.id == updated.id);
        if (idx != -1) _transfers[idx] = updated;
        if (res['backorder'] != null) {
          _transfers.insert(0, StockTransferModel.fromJson(res['backorder'] as Map<String, dynamic>));
        }
      });
      AppToast.success(context, '${updated.reference} validated.');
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
              Text('Transfers', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const Spacer(),
              IconButton(tooltip: 'Reload', icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark), onPressed: _load),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _transfers.isEmpty
                  ? Center(child: Text('No transfers found.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _transfers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final t = _transfers[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: AppTheme.borderLight)),
                          child: ListTile(
                            title: Text('${t.reference} • ${t.operationTypeName}', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              '${t.sourceLocationName ?? 'Virtual'} → ${t.destinationLocationName ?? 'Virtual'} • ${t.moves.length} line(s) • ${t.state}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                            trailing: t.state != 'DONE' && t.state != 'CANCELLED'
                                ? ElevatedButton(
                                    onPressed: () => _validate(t),
                                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue, foregroundColor: AppTheme.textOnPrimary),
                                    child: const Text('Validate'),
                                  )
                                : const Chip(label: Text('DONE')),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
