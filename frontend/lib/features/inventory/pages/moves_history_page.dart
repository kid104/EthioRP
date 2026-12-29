import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';

class MovesHistoryPage extends StatefulWidget {
  const MovesHistoryPage({super.key});

  @override
  State<MovesHistoryPage> createState() => _MovesHistoryPageState();
}

class _MovesHistoryPageState extends State<MovesHistoryPage> {
  final _ds = InventoryPhase2bDatasource();
  List<StockMoveLineModel> _lines = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await _ds.fetchMoveHistory();
      if (mounted) setState(() => _lines = rows);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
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
              Text('Moves History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
              const Spacer(),
              IconButton(tooltip: 'Reload', icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark), onPressed: _load),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _lines.isEmpty
                  ? Center(child: Text('No stock moves recorded yet.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _lines.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final ml = _lines[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: AppTheme.borderLight)),
                          child: ListTile(
                            title: Text('${ml.reference} • ${ml.productName}', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              '${ml.sourceLocationName} → ${ml.destinationLocationName}${ml.lotNumber != null ? ' • Lot/Serial: ${ml.lotNumber}' : ''}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                            trailing: Text(ml.quantity.toStringAsFixed(2), style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700)),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
