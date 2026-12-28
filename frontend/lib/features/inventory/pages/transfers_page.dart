import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';
import 'transfer_detail_page.dart';

class TransfersPage extends StatefulWidget {
  final int? initialOperationTypeId;
  /// One of: 'ALL', 'BEFORE', 'YESTERDAY', 'TODAY', 'TOMORROW', 'AFTER'
  final String initialPeriod;

  const TransfersPage({
    super.key,
    this.initialOperationTypeId,
    this.initialPeriod = 'ALL',
  });

  @override
  TransfersPageState createState() => TransfersPageState();
}

class TransfersPageState extends State<TransfersPage> {
  final _ds = InventoryPhase2bDatasource();
  final _searchCtrl = TextEditingController();

  List<StockTransferModel> _allTransfers = [];
  StockTransferModel? _selected;
  bool _loading = true;
  late String _periodFilter;
  bool _onlyReady = true;

  @override
  void initState() {
    super.initState();
    _periodFilter = widget.initialPeriod;
    _load();
  }

  @override
  void didUpdateWidget(covariant TransfersPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialOperationTypeId != widget.initialOperationTypeId ||
        oldWidget.initialPeriod != widget.initialPeriod) {
      _periodFilter = widget.initialPeriod;
      _selected = null;
      _load();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> reload() => _load();

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await _ds.fetchTransfers(
        operationTypeId: widget.initialOperationTypeId,
      );
      if (mounted) {
        setState(() {
          _allTransfers = rows;
        });
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  DateTime? _parseLocalDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final datePart = raw.split('T').first;
    final parts = datePart.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }
    final dt = DateTime.tryParse(raw)?.toLocal();
    return dt == null ? null : DateTime(dt.year, dt.month, dt.day);
  }

  bool _matchesPeriod(StockTransferModel t) {
    if (_periodFilter == 'ALL') return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    final d = _parseLocalDate(t.scheduledDate);
    if (d == null) return _periodFilter == 'TODAY';
    return switch (_periodFilter) {
      'BEFORE' => d.isBefore(yesterday),
      'YESTERDAY' => d == yesterday,
      'TODAY' => d == today,
      'TOMORROW' => d == tomorrow,
      'AFTER' => d.isAfter(tomorrow),
      _ => true,
    };
  }

  List<StockTransferModel> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _allTransfers.where((t) {
      if (_onlyReady &&
          (t.state.toUpperCase() == 'DONE' || t.state.toUpperCase() == 'CANCELLED')) {
        return false;
      }
      if (!_matchesPeriod(t)) return false;
      if (q.isEmpty) return true;
      return t.reference.toLowerCase().contains(q) ||
          (t.partnerName?.toLowerCase().contains(q) ?? false) ||
          (t.sourceDocument?.toLowerCase().contains(q) ?? false) ||
          t.operationTypeName.toLowerCase().contains(q);
    }).toList();
  }

  (String, Color) _relativeDate(StockTransferModel t) {
    final d = _parseLocalDate(t.scheduledDate);
    if (d == null) return ('-', AppTheme.textMuted);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    if (diff < -1) return ('${-diff} days ago', const Color(0xFFD93025));
    if (diff == -1) return ('Yesterday', const Color(0xFFD93025));
    if (diff == 0) return ('Today', const Color(0xFFB45309));
    if (diff == 1) return ('Tomorrow', AppTheme.textDark);
    return ('In $diff days', AppTheme.textDark);
  }

  Widget _statusBadge(String state) {
    final upper = state.toUpperCase();
    Color bg;
    Color fg;
    String label;
    if (upper == 'DONE') {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF166534);
      label = 'Done';
    } else if (upper == 'CANCELLED') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFF991B1B);
      label = 'Cancelled';
    } else if (upper == 'DRAFT') {
      bg = const Color(0xFFF3F4F6);
      fg = AppTheme.textDark;
      label = 'Draft';
    } else {
      bg = const Color(0xFF0D9488);
      fg = Colors.white;
      label = 'Ready';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selected != null) {
      return TransferDetailPage(
        transfer: _selected!,
        onBack: () => setState(() => _selected = null),
        onUpdated: (updated) {
          setState(() {
            final idx = _allTransfers.indexWhere((x) => x.id == updated.id);
            if (idx != -1) _allTransfers[idx] = updated;
            _selected = updated;
          });
        },
      );
    }

    final items = _filtered;

    return Column(
      children: [
        // Top toolbar matching image 2
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              Text(
                'Transfers',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 12),
              if (_onlyReady)
                InputChip(
                  label: const Text('Ready', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  onDeleted: () => setState(() => _onlyReady = false),
                  backgroundColor: const Color(0xFFEDE9FE),
                  deleteIconColor: const Color(0xFF714B67),
                ),
              if (_periodFilter != 'ALL') ...[
                const SizedBox(width: 6),
                InputChip(
                  label: Text(
                    _periodFilter[0] + _periodFilter.substring(1).toLowerCase(),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  onDeleted: () => setState(() => _periodFilter = 'ALL'),
                  backgroundColor: const Color(0xFFDBEAFE),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: 280,
                height: 36,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: AppTheme.borderLight),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                items.isEmpty ? '0 / 0' : '1-${items.length} / ${items.length}',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? Center(
                      child: Text(
                        'No transfers found for this filter.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: MediaQuery.of(context).size.width,
                          ),
                          child: DataTable(
                            showCheckboxColumn: false,
                            headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
                            columns: const [
                              DataColumn(label: Text('Reference', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('From', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('To', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Contact', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Scheduled Date', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Source Document', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w700))),
                            ],
                            rows: items.map((t) {
                              final rel = _relativeDate(t);
                              return DataRow(
                                onSelectChanged: (_) => setState(() => _selected = t),
                                cells: [
                                  DataCell(Text(
                                    t.reference,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textDark,
                                    ),
                                  )),
                                  DataCell(Text(t.sourceLocationName ?? 'Vendors')),
                                  DataCell(Text(t.destinationLocationName ?? 'WH/Stock')),
                                  DataCell(Text(t.partnerName ?? '')),
                                  DataCell(Text(
                                    rel.$1,
                                    style: TextStyle(
                                      color: rel.$2,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                                  DataCell(Text(t.sourceDocument ?? '')),
                                  DataCell(_statusBadge(t.state)),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}
