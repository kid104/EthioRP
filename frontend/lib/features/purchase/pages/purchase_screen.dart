import '../../../core/state/app_stores.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../../contacts/datasource/contacts_datasource.dart';
import '../../contacts/models/contact_model.dart';
import '../../inventory/datasource/inventory_datasource.dart';
import '../../inventory/datasource/inventory_phase2a_datasource.dart';
import '../../inventory/datasource/inventory_phase2b_datasource.dart';
import '../../inventory/models/product_model.dart';
import '../../inventory/models/transfer_models.dart';
import '../../inventory/models/warehouse_models.dart';
import '../datasource/purchase_datasource.dart';
import '../models/purchase_models.dart';
import 'vendor_pricelists_page.dart';
import 'purchase_analysis_page.dart';
import '../../../shared/widgets/reload_icon_button.dart';

class PurchaseScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget>? trailingActions;

  const PurchaseScreen({super.key, this.onMenuPressed, this.trailingActions});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _ds = PurchaseDatasource();
  final _contactsDs = ContactsDatasource();
  final _productsDs = InventoryDatasource();
  final _phase2aDs = InventoryPhase2aDatasource();
  final _phase2bDs = InventoryPhase2bDatasource();
  final _searchCtrl = TextEditingController();

  // Tabs: 0 = RFQs, 1 = Purchase Orders, 2 = Vendor Pricelists, 3 = Reporting
  int _activeTab = 0;
  int _viewMode = 0; // 0 = List, 1 = Kanban
  bool _loading = true;
  bool _showingForm = false;
  bool _saving = false;
  String? _busyAction; // 'save' | 'send' | 'confirm'

  List<PurchaseOrderModel> _orders = [];
  PurchaseKpiModel _kpis = const PurchaseKpiModel();
  List<ContactModel> _vendors = [];
  List<ProductModel> _products = [];
  List<OperationTypeModel> _operationTypes = [];
  List<StockLocationModel> _locations = [];

  // Form state
  PurchaseOrderModel? _selected;
  int? _vendorId;
  final _vendorRefCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  DateTime? _orderDeadline = DateTime.now();
  DateTime? _expectedArrival;
  bool _askConfirmation = false;
  int? _deliverToOpTypeId;
  int? _deliverToLocationId;
  List<PurchaseOrderLineModel> _lines = [];
  int _formSubTab = 0; // 0 = Products, 1 = Other Information

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _vendorRefCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _ds.fetchOrders(ordersOnly: _activeTab == 1, query: _searchCtrl.text),
        _ds.fetchKpis(),
        _contactsDs.getContacts(),
        _productsDs.fetchProducts(),
        _phase2bDs.fetchOperationTypes(),
        _phase2aDs.fetchLocations(archived: false, internalOnly: true),
      ]);
      if (!mounted) return;
      setState(() {
        _orders = results[0] as List<PurchaseOrderModel>;
        _kpis = results[1] as PurchaseKpiModel;
        _vendors = results[2] as List<ContactModel>;
        _products = results[3] as List<ProductModel>;
        _operationTypes = results[4] as List<OperationTypeModel>;
        _locations = results[5] as List<StockLocationModel>;
      });
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openForm([PurchaseOrderModel? order]) {
    setState(() {
      _selected = order;
      _vendorId = order?.vendorId;
      _vendorRefCtrl.text = order?.vendorRef ?? '';
      _termsCtrl.text = order?.termsAndConditions ?? '';
      _orderDeadline = order?.orderDeadline ?? DateTime.now();
      _expectedArrival = order?.expectedArrival;
      _askConfirmation = order?.askConfirmation ?? false;
      _deliverToOpTypeId = order?.deliverToOperationTypeId;
      _deliverToLocationId = order?.deliverToLocationId;
      _lines = order != null ? List.of(order.lines) : [];
      _formSubTab = 0;
      _showingForm = true;
    });
  }

  void _closeForm() {
    setState(() {
      _showingForm = false;
      _selected = null;
    });
  }

  double get _untaxedTotal => _lines
      .where((l) => l.lineType == 'PRODUCT')
      .fold<double>(0, (s, l) => s + l.quantity * l.unitPrice);

  double get _totalWithTax => _lines
      .where((l) => l.lineType == 'PRODUCT')
      .fold<double>(0, (s, l) {
        final sub = l.quantity * l.unitPrice;
        return s + sub + (sub * l.taxPercent / 100);
      });

  Future<void> _save({bool returnToList = true}) async {
    setState(() => _saving = true);
    try {
      final model = PurchaseOrderModel(
        id: _selected?.id,
        reference: _selected?.reference ?? 'New',
        vendorId: _vendorId,
        vendorRef: _vendorRefCtrl.text.trim().isEmpty ? null : _vendorRefCtrl.text.trim(),
        orderDeadline: _orderDeadline,
        expectedArrival: _expectedArrival,
        askConfirmation: _askConfirmation,
        deliverToOperationTypeId: _deliverToOpTypeId,
        deliverToLocationId: _deliverToLocationId,
        termsAndConditions: _termsCtrl.text.trim().isEmpty ? null : _termsCtrl.text.trim(),
        lines: _lines,
      );
      final saved = await _ds.saveOrder(model);
      if (!mounted) return;
      AppToast.success(context, 'Saved ${saved.reference}.');
      await _loadAll();
      if (mounted) {
        if (returnToList) {
          _closeForm();
        } else {
          _openForm(saved);
        }
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _upsertLocalOrder(PurchaseOrderModel updated) {
    final idx = _orders.indexWhere((o) => o.id == updated.id);
    setState(() {
      if (idx != -1) {
        _orders[idx] = updated;
      } else {
        _orders.insert(0, updated);
      }
    });
  }

  Future<void> _sendRfq() async {
    setState(() => _busyAction = 'send');
    try {
      if (_selected?.id == null) {
        await _save(returnToList: false);
      }
      if (_selected?.id == null) return;
      final updated = await _ds.sendRfq(_selected!.id!);
      if (!mounted) return;
      AppToast.success(context, 'RFQ ${updated.reference} marked as Sent (with pricing).');
      _upsertLocalOrder(updated);
      if (mounted) _openForm(updated);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _confirmOrder() async {
    setState(() => _busyAction = 'confirm');
    try {
      if (_selected?.id == null) {
        await _save(returnToList: false);
      }
      if (_selected?.id == null) return;
      final updated = await _ds.confirmOrder(_selected!.id!);
      AppStores.markDirty(const [
        DataTopic.inventoryOverview,
        DataTopic.inventoryTransfers,
        DataTopic.inventoryMoves,
        DataTopic.purchaseOrders,
      ]);
      if (!mounted) return;
      AppToast.success(
        context,
        updated.receiptTransferRef != null
            ? 'Order confirmed! Receipt ${updated.receiptTransferRef} created.'
            : 'Order ${updated.reference} confirmed.',
      );
      _upsertLocalOrder(updated);
      if (mounted) _openForm(updated);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _cancelOrder() async {
    if (_selected?.id == null) return;
    try {
      final updated = await _ds.cancelOrder(_selected!.id!);
      AppStores.markDirty(const [
        DataTopic.inventoryOverview,
        DataTopic.inventoryTransfers,
        DataTopic.purchaseOrders,
      ]);
      if (!mounted) return;
      AppToast.info(context, 'Order ${updated.reference} cancelled.');
      _upsertLocalOrder(updated);
      if (mounted) _openForm(updated);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    }
  }

  Future<void> _deleteOrder() async {
    if (_selected?.id == null) return;
    try {
      await _ds.deleteOrder(_selected!.id!);
      if (!mounted) return;
      AppToast.success(context, 'Order deleted.');
      await _loadAll();
      if (mounted) _closeForm();
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    }
  }

  void _addLineDialog({String lineType = 'PRODUCT'}) {
    int? prodId = _products.isNotEmpty ? _products.first.id : null;
    final descCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(
      text: _products.isNotEmpty ? _products.first.costPrice.toStringAsFixed(2) : '0',
    );
    final taxCtrl = TextEditingController(text: '0');

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(lineType == 'PRODUCT' ? 'Add a product' : 'Add $lineType'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (lineType == 'PRODUCT') ...[
                  DropdownButtonFormField<int>(
                    value: prodId,
                    decoration: const InputDecoration(labelText: 'Product'),
                    items: _products
                        .map((p) => DropdownMenuItem<int>(value: p.id, child: Text(p.name)))
                        .toList(),
                    onChanged: (v) {
                      setDlg(() {
                        prodId = v;
                        final found = _products.where((p) => p.id == v).firstOrNull;
                        if (found != null) {
                          descCtrl.text = found.name;
                          priceCtrl.text = found.costPrice.toStringAsFixed(2);
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                ],
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
                if (lineType == 'PRODUCT') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity'))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Price'))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: taxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tax %'))),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final prod = _products.where((p) => p.id == prodId).firstOrNull;
                final qty = double.tryParse(qtyCtrl.text) ?? 1;
                final price = double.tryParse(priceCtrl.text) ?? 0;
                final tax = double.tryParse(taxCtrl.text) ?? 0;
                setState(() {
                  _lines.add(PurchaseOrderLineModel(
                    productId: lineType == 'PRODUCT' ? prodId : null,
                    productName: lineType == 'PRODUCT' ? prod?.name : null,
                    lineType: lineType,
                    description: descCtrl.text.trim().isNotEmpty ? descCtrl.text.trim() : (prod?.name ?? ''),
                    quantity: qty,
                    unitPrice: price,
                    taxPercent: tax,
                    subtotal: lineType == 'PRODUCT' ? qty * price : 0,
                  ));
                });
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.shopping_bag_rounded,
          moduleTitle: 'Purchase',
          tabs: const ['Requests for Quotation', 'Purchase Orders', 'Vendor Pricelists', 'Reporting'],
          activeTabIndex: _activeTab,
          onAppsPressed: widget.onMenuPressed,
          trailingActions: [
            ReloadIconButton(onReload: _loadAll),
            const SizedBox(width: 4),
            ...?widget.trailingActions,
          ],
          onTabSelected: (index) {
            setState(() {
              _activeTab = index;
              _showingForm = false;
              _selected = null;
            });
          },
        ),
        Expanded(
          child: IndexedStack(
            index: _activeTab.clamp(0, 3),
            children: [
              (_showingForm && _activeTab == 0) ? _buildFormView() : _buildOrdersBody(),
              (_showingForm && _activeTab == 1) ? _buildFormView() : _buildOrdersBody(),
              VendorPricelistsPage(ds: _ds, vendors: _vendors, products: _products),
              PurchaseAnalysisPage(orders: _orders),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersBody() {
    final isPoTab = _activeTab == 1;
    final pageTitle = isPoTab ? 'Purchase Orders' : 'Requests for Quotation';
    final totalSum = _orders.fold<double>(0, (s, o) => s + o.total);

    return Column(
      children: [
        // Control Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: () => _openForm(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text(pageTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
              const Spacer(),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SizedBox(
                  height: 36,
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (_) => _loadAll(),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _orders.isEmpty ? '0 / 0' : '1-${_orders.length} / ${_orders.length}',
                style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
              ),
              const SizedBox(width: 12),
              ToggleButtons(
                isSelected: [_viewMode == 0, _viewMode == 1],
                onPressed: (i) => setState(() => _viewMode = i),
                borderRadius: BorderRadius.circular(4),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
                children: const [
                  Icon(Icons.view_list_outlined, size: 18),
                  Icon(Icons.view_module_outlined, size: 18),
                ],
              ),
            ],
          ),
        ),
        // KPI tiles on RFQ tab
        if (!isPoTab)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _kpiCard('${_kpis.newRfqCount}', 'New', const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
                _kpiCard('${_kpis.rfqSentCount}', 'RFQ Sent', const Color(0xFFF3F4F6), AppTheme.textDark),
                _kpiCard('${_kpis.lateRfqCount}', 'Late RFQ', const Color(0xFFFEF3C7), const Color(0xFFB45309)),
                _kpiCard('${_kpis.notAcknowledgedCount}', 'Not Acknowledged', const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
                _kpiCard('${_kpis.lateReceiptCount}', 'Late Receipt', const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
                _kpiCard('${_kpis.otdPercent.toStringAsFixed(0)} %', 'OTD', const Color(0xFFF3F4F6), AppTheme.textDark),
                _kpiCard(_kpis.avgDaysToOrder.toStringAsFixed(2), 'Days to Order', const Color(0xFFF3F4F6), AppTheme.textDark),
              ],
            ),
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _orders.isEmpty
                  ? Center(child: Text('No records found.', style: TextStyle(color: AppTheme.textMuted)))
                  : _viewMode == 0
                      ? _buildListView(isPoTab, totalSum)
                      : _buildKanbanView(),
        ),
      ],
    );
  }

  Widget _kpiCard(String value, String label, Color bg, Color fg) {
    return Container(
      width: 145,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: fg)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: fg)),
        ],
      ),
    );
  }

  Widget _statusBadge(String state) {
    Color bg;
    Color fg;
    String text;
    switch (state) {
      case 'PURCHASE_ORDER':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        text = 'Purchase Order';
        break;
      case 'RFQ_SENT':
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1D4ED8);
        text = 'RFQ Sent';
        break;
      case 'CANCELLED':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFB91C1C);
        text = 'Cancelled';
        break;
      default:
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        text = 'RFQ';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w600)),
    );
  }

  String _fmtDate(DateTime? dt) =>
      dt == null ? '-' : '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() => onPicked(picked));
    }
  }

  Widget _buildListView(bool isPoTab, double totalSum) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    showCheckboxColumn: false,
                    headingRowHeight: 42,
                    dataRowMinHeight: 44,
                    dataRowMaxHeight: 48,
                    horizontalMargin: 20,
                    columnSpacing: 24,
                    headingRowColor: WidgetStateProperty.all(AppTheme.surface),
                    dataRowColor: WidgetStateProperty.all(AppTheme.surface),
                    border: TableBorder(
                      bottom: BorderSide(color: AppTheme.borderLight),
                      horizontalInside: BorderSide(color: AppTheme.borderLight),
                    ),
                    columns: isPoTab
                        ? const [
                            DataColumn(label: Text('Reference', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Confirmation Date', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Vendor', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Company', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Buyer', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Source', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.w700)), numeric: true),
                            DataColumn(label: Text('Billing Status', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Expected Arrival', style: TextStyle(fontWeight: FontWeight.w700))),
                          ]
                        : const [
                            DataColumn(label: Text('')),
                            DataColumn(label: Text('Reference', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Vendor', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Company', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Buyer', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Order Deadline', style: TextStyle(fontWeight: FontWeight.w700))),
                            DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.w700)), numeric: true),
                            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w700))),
                          ],
                    rows: _orders.map((o) {
                      return DataRow(
                        onSelectChanged: (_) => _openForm(o),
                        cells: isPoTab
                            ? [
                                DataCell(Text(o.reference, style: const TextStyle(fontWeight: FontWeight.w700))),
                                DataCell(Text(_fmtDate(o.confirmationDate))),
                                DataCell(Text(o.vendorName ?? '-')),
                                DataCell(Text(o.companyName)),
                                DataCell(Text(o.buyerName)),
                                DataCell(Text(o.sourceDocument ?? '-')),
                                DataCell(Text(o.total.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text(o.billingStatus.replaceAll('_', ' '))),
                                DataCell(Text(_fmtDate(o.expectedArrival))),
                              ]
                            : [
                                DataCell(
                                  IconButton(
                                    icon: Icon(
                                      o.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                      color: o.favorite ? Colors.amber : AppTheme.textMuted,
                                      size: 18,
                                    ),
                                    onPressed: o.id == null
                                        ? null
                                        : () async {
                                            await _ds.toggleFavorite(o.id!);
                                            _loadAll();
                                          },
                                  ),
                                ),
                                DataCell(Text(o.reference, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryBlue))),
                                DataCell(Text(o.vendorName ?? '-')),
                                DataCell(Text(o.companyName)),
                                DataCell(Text(o.buyerName)),
                                DataCell(Text(_fmtDate(o.orderDeadline))),
                                DataCell(Text(o.total.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(_statusBadge(o.state)),
                              ],
                      );
                    }).toList(),
                  ),
                ),
                if (isPoTab)
                  Container(
                    width: constraints.maxWidth,
                    color: AppTheme.surface,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Total: ${totalSum.toStringAsFixed(2)}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKanbanView() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 340,
        mainAxisExtent: 98,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _orders.length,
      itemBuilder: (_, i) {
        final o = _orders[i];
        return InkWell(
          onTap: () => _openForm(o),
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      o.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 16,
                      color: o.favorite ? Colors.amber : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        o.vendorName ?? 'No Vendor',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppTheme.textDark),
                      ),
                    ),
                    Text(o.total.toStringAsFixed(2), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppTheme.textDark)),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Text('${o.reference}  ${_fmtDate(o.orderDeadline)}', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                    const Spacer(),
                    _statusBadge(o.state),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormView() {
    final state = _selected?.state ?? 'RFQ';
    final isConfirmed = state == 'PURCHASE_ORDER';

    return Column(
      children: [
        // Breadcrumb + action bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: () => _openForm(),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: _closeForm,
                    child: Text(
                      _activeTab == 1 ? 'Purchase Orders' : 'Requests for Quotation',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue),
                    ),
                  ),
                  Text(
                    _selected?.reference ?? 'New',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                  ),
                ],
              ),
              const Spacer(),
              if (_selected?.receiptTransferRef != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OutlinedButton.icon(
                    onPressed: () => AppToast.info(context, 'Linked Receipt: ${_selected!.receiptTransferRef}'),
                    icon: const Icon(Icons.local_shipping_outlined, size: 16),
                    label: Text('1 Receipt (${_selected!.receiptTransferRef})'),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: (_saving || _busyAction != null)
                    ? null
                    : () => _save(returnToList: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                  elevation: 0,
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined, size: 16),
                label: Text(_saving ? 'Saving...' : 'Save'),
              ),
            ],
          ),
        ),
        // Workflow action bar + chevron status
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              if (state == 'RFQ' || state == 'RFQ_SENT') ...[
                ElevatedButton.icon(
                  onPressed: (_saving || _busyAction != null) ? null : _sendRfq,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: AppTheme.textOnPrimary,
                    elevation: 0,
                  ),
                  icon: _busyAction == 'send'
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 15),
                  label: Text(_busyAction == 'send' ? 'Sending...' : 'Send RFQ'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: (_saving || _busyAction != null) ? null : _confirmOrder,
                  icon: _busyAction == 'confirm'
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline, size: 16),
                  label: Text(_busyAction == 'confirm' ? 'Confirming...' : 'Confirm Order'),
                ),
                const SizedBox(width: 8),
              ],
              if (state != 'CANCELLED' && _selected?.id != null) ...[
                OutlinedButton(
                  onPressed: _cancelOrder,
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
              ],
              if (state == 'CANCELLED' && _selected?.id != null) ...[
                OutlinedButton(
                  onPressed: _deleteOrder,
                  style: OutlinedButton.styleFrom(foregroundColor: AppTheme.danger),
                  child: const Text('Delete'),
                ),
                const SizedBox(width: 8),
              ],
              const Spacer(),
              _stateChip('RFQ', state == 'RFQ'),
              const Icon(Icons.chevron_right, size: 16),
              _stateChip('RFQ Sent', state == 'RFQ_SENT'),
              const Icon(Icons.chevron_right, size: 16),
              _stateChip('Purchase Order', isConfirmed),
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            DropdownButtonFormField<int?>(
                              value: _vendors.any((v) => v.id == _vendorId) ? _vendorId : null,
                              decoration: const InputDecoration(labelText: 'Vendor'),
                              items: [
                                const DropdownMenuItem<int?>(value: null, child: Text('Select vendor...')),
                                ..._vendors.map((v) => DropdownMenuItem<int?>(value: v.id, child: Text(v.name))),
                              ],
                              onChanged: (v) => setState(() => _vendorId = v),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _vendorRefCtrl,
                              decoration: const InputDecoration(labelText: 'Vendor Reference'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => _pickDate(
                                current: _orderDeadline,
                                onPicked: (d) => _orderDeadline = d,
                              ),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Order Deadline',
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (_orderDeadline != null)
                                        IconButton(
                                          tooltip: 'Clear date',
                                          icon: const Icon(Icons.close, size: 16),
                                          onPressed: () => setState(() => _orderDeadline = null),
                                        ),
                                      const Padding(
                                        padding: EdgeInsets.only(right: 10),
                                        child: Icon(Icons.calendar_today_outlined, size: 18),
                                      ),
                                    ],
                                  ),
                                ),
                                child: Text(
                                  _orderDeadline == null ? 'Select date...' : _fmtDate(_orderDeadline),
                                  style: TextStyle(
                                    color: _orderDeadline == null ? AppTheme.textMuted : AppTheme.textDark,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<int?>(
                              value: _operationTypes.any((o) => o.id == _deliverToOpTypeId) ? _deliverToOpTypeId : null,
                              decoration: const InputDecoration(labelText: 'Deliver To (Operation Type)'),
                              items: [
                                const DropdownMenuItem<int?>(value: null, child: Text('Default Receipts')),
                                ..._operationTypes.map((o) => DropdownMenuItem<int?>(value: o.id, child: Text(o.name))),
                              ],
                              onChanged: (v) => setState(() => _deliverToOpTypeId = v),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<int?>(
                              value: _locations.any((l) => l.id == _deliverToLocationId) ? _deliverToLocationId : null,
                              decoration: const InputDecoration(labelText: 'Destination Location'),
                              items: [
                                const DropdownMenuItem<int?>(value: null, child: Text('Default Stock Location')),
                                ..._locations.map((l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName))),
                              ],
                              onChanged: (v) => setState(() => _deliverToLocationId = v),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Checkbox(
                                  value: _askConfirmation,
                                  onChanged: (v) => setState(() => _askConfirmation = v ?? false),
                                ),
                                const Text('Ask confirmation'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Sub tabs
                  Row(
                    children: [
                      _subTabBtn('Products', 0),
                      _subTabBtn('Other Information', 1),
                    ],
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  if (_formSubTab == 0) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Product / Description')),
                          DataColumn(label: Text('Quantity'), numeric: true),
                          DataColumn(label: Text('Received'), numeric: true),
                          DataColumn(label: Text('Billed'), numeric: true),
                          DataColumn(label: Text('Unit Price'), numeric: true),
                          DataColumn(label: Text('Taxes %'), numeric: true),
                          DataColumn(label: Text('Amount'), numeric: true),
                          DataColumn(label: Text('')),
                        ],
                        rows: List.generate(_lines.length, (i) {
                          final l = _lines[i];
                          final amt = l.lineType == 'PRODUCT' ? l.quantity * l.unitPrice : 0.0;
                          return DataRow(cells: [
                            DataCell(Text(l.description.isNotEmpty ? l.description : (l.productName ?? '-'))),
                            DataCell(Text(l.lineType == 'PRODUCT' ? l.quantity.toStringAsFixed(2) : '')),
                            DataCell(Text(l.lineType == 'PRODUCT' ? l.receivedQty.toStringAsFixed(2) : '')),
                            DataCell(Text(l.lineType == 'PRODUCT' ? l.billedQty.toStringAsFixed(2) : '')),
                            DataCell(Text(l.lineType == 'PRODUCT' ? l.unitPrice.toStringAsFixed(2) : '')),
                            DataCell(Text(l.lineType == 'PRODUCT' ? l.taxPercent.toStringAsFixed(1) : '')),
                            DataCell(Text(l.lineType == 'PRODUCT' ? amt.toStringAsFixed(2) : '')),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                                onPressed: () => setState(() => _lines.removeAt(i)),
                              ),
                            ),
                          ]);
                        }),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      children: [
                        TextButton(onPressed: () => _addLineDialog(lineType: 'PRODUCT'), child: const Text('Add a product')),
                        TextButton(onPressed: () => _addLineDialog(lineType: 'SECTION'), child: const Text('Add a section')),
                        TextButton(onPressed: () => _addLineDialog(lineType: 'NOTE'), child: const Text('Add a note')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _termsCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: 'Define your terms and conditions ...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 32),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Untaxed Amount:  ${_untaxedTotal.toStringAsFixed(2)}', style: TextStyle(fontSize: 13.5, color: AppTheme.textDark)),
                            const SizedBox(height: 4),
                            Text('Total:  ${_totalWithTax.toStringAsFixed(2)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                          ],
                        ),
                      ],
                    ),
                  ] else ...[
                    Text('Order Deadline: ${_fmtDate(_orderDeadline)}'),
                    const SizedBox(height: 8),
                    Text('Expected Arrival: ${_fmtDate(_expectedArrival)}'),
                    const SizedBox(height: 8),
                    Text('Source Document: ${_selected?.sourceDocument ?? '-'}'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stateChip(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppTheme.primaryBlueLight : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? AppTheme.primaryBlue : AppTheme.textMuted,
        ),
      ),
    );
  }

  Widget _subTabBtn(String label, int index) {
    final active = _formSubTab == index;
    return InkWell(
      onTap: () => setState(() => _formSubTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppTheme.primaryBlue : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppTheme.primaryBlue : AppTheme.textDark,
          ),
        ),
      ),
    );
  }
}
