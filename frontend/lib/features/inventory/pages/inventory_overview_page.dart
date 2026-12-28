import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';

/// Callback signature when a user clicks an overview card or one of its 5 time bars.
/// [period] is one of: 'ALL', 'BEFORE', 'YESTERDAY', 'TODAY', 'TOMORROW', 'AFTER'.
typedef OpenOperationTypeCallback = void Function(int operationTypeId, String period);

class InventoryOverviewPage extends StatefulWidget {
  final OpenOperationTypeCallback? onOpenOperationType;
  const InventoryOverviewPage({super.key, this.onOpenOperationType});

  @override
  InventoryOverviewPageState createState() => InventoryOverviewPageState();
}

class InventoryOverviewPageState extends State<InventoryOverviewPage> {
  final _ds = InventoryPhase2bDatasource();
  final _searchCtrl = TextEditingController();

  List<OperationOverviewCardModel> _cards = [];
  List<StockTransferModel> _allTransfers = [];
  bool _loading = true;
  String _searchQuery = '';
  String _filterCode = 'ALL'; // ALL | INCOMING | OUTGOING | INTERNAL

  @override
  void initState() {
    super.initState();
    _load();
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
      final results = await Future.wait([
        _ds.fetchOverview(),
        _ds.fetchTransfers(),
      ]);
      if (!mounted) return;
      setState(() {
        _cards = results[0] as List<OperationOverviewCardModel>;
        _allTransfers = results[1] as List<StockTransferModel>;
      });
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Bucket open transfers for a given operationTypeId into:
  /// [BEFORE, YESTERDAY, TODAY, TOMORROW, AFTER]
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

  Map<String, int> _bucketsFor(int operationTypeId) {
    final counts = <String, int>{
      'BEFORE': 0,
      'YESTERDAY': 0,
      'TODAY': 0,
      'TOMORROW': 0,
      'AFTER': 0,
    };
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    for (final t in _allTransfers) {
      if (t.operationTypeId != operationTypeId) continue;
      if (t.state.toUpperCase() == 'DONE' || t.state.toUpperCase() == 'CANCELLED') {
        continue;
      }
      final d = _parseLocalDate(t.scheduledDate);
      if (d == null) {
        counts['TODAY'] = counts['TODAY']! + 1;
        continue;
      }
      if (d.isBefore(yesterday)) {
        counts['BEFORE'] = counts['BEFORE']! + 1;
      } else if (d == yesterday) {
        counts['YESTERDAY'] = counts['YESTERDAY']! + 1;
      } else if (d == today) {
        counts['TODAY'] = counts['TODAY']! + 1;
      } else if (d == tomorrow) {
        counts['TOMORROW'] = counts['TOMORROW']! + 1;
      } else {
        counts['AFTER'] = counts['AFTER']! + 1;
      }
    }
    return counts;
  }

  List<OperationOverviewCardModel> get _filteredCards {
    final q = _searchQuery.trim().toLowerCase();
    return _cards.where((c) {
      final matchesFilter = _filterCode == 'ALL' || c.code.toUpperCase() == _filterCode;
      final matchesQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          (c.warehouseName?.toLowerCase().contains(q) ?? false) ||
          c.code.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  String _buttonLabel(OperationOverviewCardModel c) {
    final code = c.code.toUpperCase();
    final name = c.name.toLowerCase();
    if (code == 'INCOMING' || name.contains('receipt')) {
      return '${c.toProcessCount} To Receive';
    }
    if (code == 'OUTGOING' || name.contains('deliver')) {
      return '${c.toProcessCount} To Deliver';
    }
    return '${c.toProcessCount} To Process';
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredCards;

    return Column(
      children: [
        // Top control bar matching Odoo Inventory Overview
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              Text(
                'Inventory Overview',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SizedBox(
                  height: 36,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search, size: 18),
                            contentPadding: EdgeInsets.zero,
                            filled: true,
                            fillColor: AppTheme.surface,
                            border: OutlineInputBorder(
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
                              borderSide: BorderSide(color: AppTheme.borderLight),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
                              borderSide: BorderSide(color: AppTheme.borderLight),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          border: Border(
                            top: BorderSide(color: AppTheme.borderLight),
                            right: BorderSide(color: AppTheme.borderLight),
                            bottom: BorderSide(color: AppTheme.borderLight),
                          ),
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                        ),
                        child: PopupMenuButton<String>(
                          tooltip: 'Filter Operation Type',
                          icon: Icon(Icons.arrow_drop_down, size: 20, color: AppTheme.textDark),
                          onSelected: (v) => setState(() => _filterCode = v),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'ALL', child: Text('All Operations')),
                            PopupMenuItem(value: 'INCOMING', child: Text('Receipts')),
                            PopupMenuItem(value: 'OUTGOING', child: Text('Delivery Orders')),
                            PopupMenuItem(value: 'INTERNAL', child: Text('Internal Transfers')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                items.isEmpty ? '0 / 0' : '1-${items.length} / ${items.length}',
                style: TextStyle(fontSize: 13, color: AppTheme.textDark),
              ),
            ],
          ),
        ),
        // Body grid
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? Center(
                      child: Text(
                        'No operation types configured yet. Create one in Operation Types.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 560,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        mainAxisExtent: 290,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final c = items[i];
                        final buckets = _bucketsFor(c.operationTypeId);
                        final totalOps = c.lateCount + c.todayCount + c.futureCount;
                        return _OverviewCard(
                          card: c,
                          buttonLabel: _buttonLabel(c),
                          waitingCount: c.todayCount,
                          lateCount: c.lateCount,
                          operationsCount: totalOps > 0 ? totalOps : c.toProcessCount,
                          buckets: buckets,
                          onOpen: (period) => widget.onOpenOperationType?.call(c.operationTypeId, period),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final OperationOverviewCardModel card;
  final String buttonLabel;
  final int waitingCount;
  final int lateCount;
  final int operationsCount;
  final Map<String, int> buckets;
  final ValueChanged<String> onOpen;

  const _OverviewCard({
    required this.card,
    required this.buttonLabel,
    required this.waitingCount,
    required this.lateCount,
    required this.operationsCount,
    required this.buckets,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final specs = [
      ('BEFORE', 'Before', const Color(0xFFE35A6E)),
      ('YESTERDAY', 'Yesterday', const Color(0xFFEF7E56)),
      ('TODAY', 'Today', const Color(0xFFF5A65B)),
      ('TOMORROW', 'Tomorrow', const Color(0xFF60A5FA)),
      ('AFTER', 'After', const Color(0xFF34D399)),
    ];

    final maxCount = specs.fold<int>(
      1,
      (prev, s) => (buckets[s.$1] ?? 0) > prev ? (buckets[s.$1] ?? 0) : prev,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  card.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryBlue,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: Icon(Icons.more_vert, size: 18, color: AppTheme.textDark),
                onSelected: (v) {
                  if (v == 'open') onOpen('ALL');
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'open', child: Text('View Transfers')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElevatedButton(
                onPressed: () => onOpen('ALL'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF714B67),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 150,
                child: Column(
                  children: [
                    if (waitingCount > 0 || card.code.toUpperCase() == 'OUTGOING')
                      _statRow('Waiting', waitingCount),
                    _statRow('Late', lateCount),
                    _statRow('Operations', operationsCount),
                  ],
                ),
              ),
              const SizedBox(width: 24),
            ],
          ),
          const Spacer(),
          // 5 interactive sections: Before, Yesterday, Today, Tomorrow, After
          SizedBox(
            height: 124,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: specs.map((s) {
                final key = s.$1;
                final label = s.$2;
                final color = s.$3;
                final count = buckets[key] ?? 0;
                final barHeight = count == 0 ? 0.0 : (112.0 * (count / maxCount)).clamp(16.0, 112.0);
                final orderLabel = count == 1 ? 'order' : 'orders';
                return Expanded(
                  child: Tooltip(
                    message: '$label: $count $orderLabel',
                    preferBelow: false,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onOpen(key),
                        child: Container(
                          height: 124,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          alignment: Alignment.bottomCenter,
                          child: count == 0
                              ? Container(
                                  height: 4,
                                  color: Colors.transparent,
                                )
                              : Container(
                                  width: double.infinity,
                                  height: barHeight,
                                  color: color,
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: AppTheme.textDark)),
          const Spacer(),
          Text('$value', style: TextStyle(fontSize: 12.5, color: AppTheme.textDark)),
        ],
      ),
    );
  }
}
