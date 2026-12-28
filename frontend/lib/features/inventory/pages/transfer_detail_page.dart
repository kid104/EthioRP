import 'package:material_ui/material_ui.dart';
import '../../../core/state/app_stores.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2b_datasource.dart';
import '../models/transfer_models.dart';

class TransferDetailPage extends StatefulWidget {
  final StockTransferModel transfer;
  final VoidCallback onBack;
  final ValueChanged<StockTransferModel> onUpdated;

  const TransferDetailPage({
    super.key,
    required this.transfer,
    required this.onBack,
    required this.onUpdated,
  });

  @override
  State<TransferDetailPage> createState() => _TransferDetailPageState();
}

class _TransferDetailPageState extends State<TransferDetailPage> {
  final _ds = InventoryPhase2bDatasource();
  late StockTransferModel _transfer;
  int _activeSubTab = 0; // 0 = Operations, 1 = Additional Info, 2 = Note
  bool _busy = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _transfer = widget.transfer;
  }

  Future<void> _validate({bool? createBackorder}) async {
    if (_transfer.id == null) return;
    setState(() => _busy = true);
    try {
      final res = await _ds.validateTransfer(
        _transfer.id!,
        createBackorder: createBackorder,
      );
      if (!mounted) return;
      if (res['needsBackorderConfirmation'] == true) {
        setState(() => _busy = false);
        final choice = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.surface,
            title: Text(
              'Create Backorder?',
              style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
            ),
            content: Text(
              'You processed less than the initial demand. Create a backorder for the remaining units?',
              style: TextStyle(color: AppTheme.textMuted),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('No Backorder'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Create Backorder'),
              ),
            ],
          ),
        );
        if (choice != null) {
          await _validate(createBackorder: choice);
        }
        return;
      }

      final updated = StockTransferModel.fromJson(
        res['validated'] as Map<String, dynamic>,
      );
      AppStores.markDirty(const [
        DataTopic.inventoryOverview,
        DataTopic.inventoryTransfers,
        DataTopic.inventoryMoves,
        DataTopic.inventoryProducts,
      ]);
      setState(() {
        _transfer = updated;
        _busy = false;
      });
      widget.onUpdated(updated);
      AppToast.success(context, '${updated.reference} validated.');
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        AppToast.error(context, '$e');
      }
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, $h:$m $ampm';
  }

  bool get _isLate {
    if (_transfer.state == 'DONE' || _transfer.state == 'CANCELLED') return false;
    final dt = DateTime.tryParse(_transfer.scheduledDate ?? '')?.toLocal();
    if (dt == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    return d.isBefore(today);
  }

  @override
  Widget build(BuildContext context) {
    final isDone = _transfer.state.toUpperCase() == 'DONE';
    final isCancelled = _transfer.state.toUpperCase() == 'CANCELLED';
    final isReady = !isDone && !isCancelled;

    return Column(
      children: [
        // Breadcrumb bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: widget.onBack,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  side: BorderSide(color: AppTheme.borderLight),
                ),
                child: const Text('Back'),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: widget.onBack,
                        child: Text(
                          'Transfers / ${_transfer.operationTypeName}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _transfer.reference,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.swap_horiz_rounded, size: 16, color: AppTheme.primaryBlue),
                    const SizedBox(width: 6),
                    Text(
                      '${_transfer.moves.length} Moves',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Action buttons + Status pipeline
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.bgTint,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              if (isReady) ...[
                ElevatedButton(
                  onPressed: _busy ? null : () => _validate(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF714B67),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Validate', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
              ],
              OutlinedButton(
                onPressed: () => AppToast.success(context, 'Print view coming soon.'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppTheme.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  side: BorderSide(color: AppTheme.borderLight),
                ),
                child: Text('Print', style: TextStyle(color: AppTheme.textDark)),
              ),
              const Spacer(),
              // Status pipeline: Draft -> Ready -> Done
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _stageChip('Draft', _transfer.state.toUpperCase() == 'DRAFT'),
                  const SizedBox(width: 2),
                  _stageChip('Ready', isReady && _transfer.state.toUpperCase() != 'DRAFT'),
                  const SizedBox(width: 2),
                  _stageChip('Done', isDone),
                ],
              ),
            ],
          ),
        ),
        // Form Sheet
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Star + Reference heading
                  Row(
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          _isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                          size: 28,
                          color: _isFavorite ? const Color(0xFFF59E0B) : AppTheme.textMuted,
                        ),
                        onPressed: () => setState(() => _isFavorite = !_isFavorite),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _transfer.reference,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 2-column metadata grid
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _metaRow(
                              'Receive From',
                              _transfer.partnerName?.isNotEmpty == true
                                  ? _transfer.partnerName!
                                  : (_transfer.sourceLocationName ?? 'Vendors'),
                            ),
                            _metaRow('Operation Type', _transfer.operationTypeName),
                            _metaRow(
                              'Destination Location',
                              _transfer.destinationLocationName ?? 'WH/Stock',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 40),
                      Expanded(
                        child: Column(
                          children: [
                            _metaRow(
                              'Scheduled Date',
                              _formatDate(_transfer.scheduledDate),
                              valueColor: _isLate ? const Color(0xFFD93025) : null,
                            ),
                            _metaRow(
                              'Source Document',
                              _transfer.sourceDocument?.isNotEmpty == true
                                  ? _transfer.sourceDocument!
                                  : '-',
                            ),
                            if (_transfer.backorderOfReference != null)
                              _metaRow('Backorder of', _transfer.backorderOfReference!),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Sub-tabs: Operations | Additional Info | Note
                  Row(
                    children: [
                      _subTabButton(0, 'Operations'),
                      _subTabButton(1, 'Additional Info'),
                      _subTabButton(2, 'Note'),
                    ],
                  ),
                  Container(height: 1, color: AppTheme.borderLight),
                  const SizedBox(height: 12),
                  if (_activeSubTab == 0) _buildOperationsTable(),
                  if (_activeSubTab == 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _metaRow('Operation Code', _transfer.operationCode),
                          _metaRow('Backorder Policy', _transfer.backorderPolicy),
                          _metaRow('State', _transfer.state),
                        ],
                      ),
                    ),
                  if (_activeSubTab == 2)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _transfer.sourceDocument?.isNotEmpty == true
                            ? 'Linked to source document ${_transfer.sourceDocument}.'
                            : 'No internal notes recorded for this transfer.',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stageChip(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEDE9FE) : const Color(0xFFF3F4F6),
        border: Border.all(
          color: active ? const Color(0xFF714B67) : AppTheme.borderLight,
        ),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? const Color(0xFF714B67) : AppTheme.textMuted,
        ),
      ),
    );
  }

  Widget _metaRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 155,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: valueColor ?? AppTheme.textDark,
                fontWeight: valueColor != null ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _subTabButton(int index, String label) {
    final active = _activeSubTab == index;
    return InkWell(
      onTap: () => setState(() => _activeSubTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: active ? AppTheme.borderLight : Colors.transparent,
            ),
            left: BorderSide(
              color: active ? AppTheme.borderLight : Colors.transparent,
            ),
            right: BorderSide(
              color: active ? AppTheme.borderLight : Colors.transparent,
            ),
          ),
          color: active ? AppTheme.surface : Colors.transparent,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppTheme.textDark : AppTheme.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildOperationsTable() {
    if (_transfer.moves.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'No product lines on this transfer.',
          style: TextStyle(color: AppTheme.textMuted),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 720),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
          columns: const [
            DataColumn(label: Text('Product', style: TextStyle(fontWeight: FontWeight.w700))),
            DataColumn(label: Text('Demand', style: TextStyle(fontWeight: FontWeight.w700)), numeric: true),
            DataColumn(label: Text('Quantity', style: TextStyle(fontWeight: FontWeight.w700)), numeric: true),
            DataColumn(label: Text('Lot / Serial', style: TextStyle(fontWeight: FontWeight.w700))),
            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w700))),
          ],
          rows: _transfer.moves.map((m) {
            return DataRow(
              cells: [
                DataCell(Text(
                  m.productName,
                  style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w500),
                )),
                DataCell(Text(m.demandQuantity.toStringAsFixed(2))),
                DataCell(Text(m.doneQuantity.toStringAsFixed(2))),
                DataCell(Text(m.lotNumber?.isNotEmpty == true ? m.lotNumber! : '-')),
                DataCell(Text(m.state)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
