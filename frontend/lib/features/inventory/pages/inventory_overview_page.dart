import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';

class InventoryOverviewPage extends StatefulWidget {
  final ValueChanged<int>? onOpenOperationType;
  const InventoryOverviewPage({super.key, this.onOpenOperationType});

  @override
  State<InventoryOverviewPage> createState() => _InventoryOverviewPageState();
}

class _InventoryOverviewPageState extends State<InventoryOverviewPage> {
  final _ds = InventoryPhase2bDatasource();
  final _searchCtrl = TextEditingController();

  List<OperationOverviewCardModel> _cards = [];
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

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await _ds.fetchOverview();
      if (mounted) setState(() => _cards = rows);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
    final maxBarValue = items.fold<int>(
      1,
      (prev, c) {
        final v = c.toProcessCount > c.lateCount ? c.toProcessCount : c.lateCount;
        final total = c.lateCount + c.todayCount + c.futureCount;
        final candidate = total > v ? total : v;
        return candidate > prev ? candidate : prev;
      },
    );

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
              const SizedBox(width: 6),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                padding: EdgeInsets.zero,
                icon: Icon(Icons.settings_rounded, size: 17, color: AppTheme.textDark),
                onSelected: (v) {
                  if (v == 'reload') _load();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'reload', child: Text('Reload Overview')),
                ],
              ),
              const Spacer(),
              // Centered search bar with filter dropdown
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
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      iconSize: 18,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      onPressed: null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Container(width: 1, height: 20, color: AppTheme.borderLight),
                    IconButton(
                      iconSize: 18,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      onPressed: null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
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
                        final totalOps = c.lateCount + c.todayCount + c.futureCount;
                        final barMetric = c.lateCount > 0 ? c.lateCount : c.toProcessCount;
                        final barRatio = (barMetric / maxBarValue).clamp(0.08, 1.0);
                        return _OverviewCard(
                          card: c,
                          buttonLabel: _buttonLabel(c),
                          waitingCount: c.todayCount,
                          lateCount: c.lateCount,
                          operationsCount: totalOps > 0 ? totalOps : c.toProcessCount,
                          barRatio: barMetric == 0 ? 0.0 : barRatio,
                          onOpen: () => widget.onOpenOperationType?.call(c.operationTypeId),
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
  final double barRatio;
  final VoidCallback onOpen;

  const _OverviewCard({
    required this.card,
    required this.buttonLabel,
    required this.waitingCount,
    required this.lateCount,
    required this.operationsCount,
    required this.barRatio,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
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
          // Title + overflow menu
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
                  if (v == 'open') onOpen();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'open', child: Text('View Transfers')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Action button on left + stats table on right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElevatedButton(
                onPressed: onOpen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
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
          // Bottom bar chart matching the red/coral bar in the mockup
          SizedBox(
            height: 118,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: barRatio <= 0
                  ? const SizedBox.shrink()
                  : Container(
                      width: 64,
                      height: 118 * barRatio,
                      color: const Color(0xFFE35A6E),
                    ),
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
          Text(
            label,
            style: TextStyle(fontSize: 12.5, color: AppTheme.textDark),
          ),
          const Spacer(),
          Text(
            '$value',
            style: TextStyle(fontSize: 12.5, color: AppTheme.textDark),
          ),
        ],
      ),
    );
  }
}
