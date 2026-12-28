import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../models/product_model.dart';
import '../service/inventory_service.dart';
import '../utils/product_csv_exporter.dart';
import '../widgets/product_kanban_card.dart';
import 'inventory_overview_page.dart';
import 'locations_page.dart';
import 'moves_history_page.dart';
import 'operation_types_page.dart';
import 'physical_inventory_page.dart';
import 'product_form_page.dart';
import 'replenishment_page.dart';
import 'transfers_page.dart';
import 'warehouses_page.dart';
import '../../../shared/widgets/reload_icon_button.dart';

class InventoryScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget>? trailingActions;

  const InventoryScreen({super.key, this.onMenuPressed, this.trailingActions});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final InventoryService _service = InventoryService();
  final TextEditingController _searchCtrl = TextEditingController();

  // 0=Overview, 1=Transfers, 2=Products, 3=Physical Inventory,
  // 4=Replenishment, 5=Moves History, 6=Warehouses, 7=Locations, 8=Operation Types
  int _activeTab = 0;
  final Set<int> _visitedTabs = {2};
  int _warehousesResetToken = 0;
  int _locationsResetToken = 0;
  int? _selectedOperationTypeId;
  String _selectedPeriod = 'ALL';
  final _overviewKey = GlobalKey<InventoryOverviewPageState>();
  final _transfersKey = GlobalKey<TransfersPageState>();
  final _physicalKey = GlobalKey<PhysicalInventoryPageState>();
  final _replenishmentKey = GlobalKey<ReplenishmentPageState>();
  final _movesKey = GlobalKey<MovesHistoryPageState>();
  final _warehousesKey = GlobalKey<WarehousesPageState>();
  final _locationsKey = GlobalKey<LocationsPageState>();
  final _opTypesKey = GlobalKey<OperationTypesPageState>();

  int _viewMode = 0; // 0 = Kanban, 1 = List
  int _currentPage = 0;
  static const int _pageSize = 40;

  bool _loading = true;
  bool _showArchived = false;
  List<ProductModel> _products = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      final list = await _service.listProducts(
        query: _searchCtrl.text,
        archived: _showArchived,
      );
      if (!mounted) return;
      setState(() {
        _products = list;
        _currentPage = 0;
      });
    } catch (e) {
      if (mounted) AppToast.error(context, 'Could not load products: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int get _totalPages =>
      _products.isEmpty ? 1 : ((_products.length - 1) ~/ _pageSize) + 1;

  List<ProductModel> get _pagedProducts {
    if (_products.isEmpty) return const [];
    final safe = _currentPage.clamp(0, _totalPages - 1);
    final start = safe * _pageSize;
    final end = (start + _pageSize).clamp(0, _products.length);
    return start >= end ? const [] : _products.sublist(start, end);
  }

  String get _pageRangeLabel {
    if (_products.isEmpty) return '0 / 0';
    final start = _currentPage * _pageSize + 1;
    final end = (start + _pageSize - 1).clamp(1, _products.length);
    return '$start-$end / ${_products.length}';
  }

  Future<void> _openForm([ProductModel? product]) async {
    final res = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) =>
            ProductFormPage(initialProduct: product, service: _service),
      ),
    );
    if (res == null) return;
    final removedId = res['removedId'] as int?;
    final saved = res['saved'] as ProductModel?;
    setState(() {
      if (removedId != null) {
        _products.removeWhere((p) => p.id == removedId);
      } else if (saved != null) {
        final idx = _products.indexWhere((p) => p.id == saved.id);
        if (idx != -1) {
          _products[idx] = saved;
        } else {
          _products.insert(0, saved);
        }
      }
    });
  }

  Future<void> _toggleFavorite(ProductModel product) async {
    if (product.id == null) return;
    try {
      final updated = await _service.toggleFavorite(product.id!);
      if (!mounted) return;
      setState(() {
        final idx = _products.indexWhere((p) => p.id == updated.id);
        if (idx != -1) _products[idx] = updated;
        _products.sort((a, b) {
          if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      });
    } catch (e) {
      if (mounted) AppToast.error(context, 'Could not update favorite: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.inventory_2_rounded,
          moduleTitle: 'Inventory',
          tabs: const [
            'Overview',
            'Transfers',
            'Products',
            'Physical Inventory',
            'Replenishment',
            'Moves History',
            'Warehouses',
            'Locations',
            'Operation Types',
          ],
          activeTabIndex: _activeTab,
          onAppsPressed: widget.onMenuPressed,
          trailingActions: [
            ReloadIconButton(
              onReload: () async {
                switch (_activeTab) {
                  case 0:
                    await _overviewKey.currentState?.reload();
                    break;
                  case 1:
                    await _transfersKey.currentState?.reload();
                    break;
                  case 2:
                    await _loadProducts();
                    break;
                  case 3:
                    await _physicalKey.currentState?.reload();
                    break;
                  case 4:
                    await _replenishmentKey.currentState?.reload();
                    break;
                  case 5:
                    await _movesKey.currentState?.reload();
                    break;
                  case 6:
                    await _warehousesKey.currentState?.reload();
                    break;
                  case 7:
                    await _locationsKey.currentState?.reload();
                    break;
                  case 8:
                    await _opTypesKey.currentState?.reload();
                    break;
                }
              },
            ),
            const SizedBox(width: 4),
            ...?widget.trailingActions,
          ],
          onTabSelected: (index) => setState(() {
            _activeTab = index;
            _visitedTabs.add(index);
            if (index == 6) _warehousesResetToken++;
            if (index == 7) _locationsResetToken++;
            if (index != 1) {
              _selectedOperationTypeId = null;
              _selectedPeriod = 'ALL';
            }
          }),
        ),
        Expanded(
          child: IndexedStack(
            index: _activeTab.clamp(0, 8),
            children: [
              _visitedTabs.contains(0)
                  ? InventoryOverviewPage(
                      key: _overviewKey,
                      onOpenOperationType: (opId, period) => setState(() {
                        _selectedOperationTypeId = opId;
                        _selectedPeriod = period;
                        _activeTab = 1;
                        _visitedTabs.add(1);
                      }),
                    )
                  : const SizedBox.shrink(),
              _visitedTabs.contains(1)
                  ? TransfersPage(
                      key: _transfersKey,
                      initialOperationTypeId: _selectedOperationTypeId,
                      initialPeriod: _selectedPeriod,
                    )
                  : const SizedBox.shrink(),
              _visitedTabs.contains(2)
                  ? _buildProductsView()
                  : const SizedBox.shrink(),
              _visitedTabs.contains(3)
                  ? PhysicalInventoryPage(key: _physicalKey)
                  : const SizedBox.shrink(),
              _visitedTabs.contains(4)
                  ? ReplenishmentPage(key: _replenishmentKey)
                  : const SizedBox.shrink(),
              _visitedTabs.contains(5)
                  ? MovesHistoryPage(key: _movesKey)
                  : const SizedBox.shrink(),
              _visitedTabs.contains(6)
                  ? WarehousesPage(
                      key: _warehousesKey,
                      resetToken: _warehousesResetToken,
                    )
                  : const SizedBox.shrink(),
              _visitedTabs.contains(7)
                  ? LocationsPage(
                      key: _locationsKey,
                      resetToken: _locationsResetToken,
                    )
                  : const SizedBox.shrink(),
              _visitedTabs.contains(8)
                  ? OperationTypesPage(key: _opTypesKey)
                  : const SizedBox.shrink(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductsView() {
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
                onPressed: () => _openForm(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text(
                'Products',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 6),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                color: AppTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: AppTheme.borderLight),
                ),
                icon: Icon(
                  Icons.settings_rounded,
                  size: 18,
                  color: AppTheme.textDark,
                ),
                onSelected: (value) {
                  if (value == 'export') {
                    ProductCsvExporter.export(
                      context,
                      _products,
                      isArchivedView: _showArchived,
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem<String>(
                    value: 'export',
                    child: Row(
                      children: [
                        Icon(
                          Icons.download_rounded,
                          size: 18,
                          color: AppTheme.textDark,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Export All',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SizedBox(
                    height: 36,
                    child: TextField(
                      controller: _searchCtrl,
                      onSubmitted: (_) => _loadProducts(),
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilterChip(
                label: Text(
                  _showArchived ? 'Archived' : 'Active',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _showArchived
                        ? AppTheme.primaryBlue
                        : AppTheme.textDark,
                  ),
                ),
                selected: _showArchived,
                onSelected: (v) {
                  setState(() => _showArchived = v);
                  _loadProducts();
                },
                selectedColor: AppTheme.primaryBlueLight,
                checkmarkColor: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 12),
              Text(
                _pageRangeLabel,
                style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
              ),
              IconButton(
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage--)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                onPressed: _currentPage + 1 < _totalPages
                    ? () => setState(() => _currentPage++)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
              ToggleButtons(
                isSelected: [_viewMode == 0, _viewMode == 1],
                onPressed: (i) => setState(() => _viewMode = i),
                borderRadius: BorderRadius.circular(8),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
                children: const [
                  Icon(Icons.grid_view_rounded, size: 18),
                  Icon(Icons.view_list_rounded, size: 18),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _products.isEmpty
              ? Center(
                  child: Text(
                    _showArchived ? 'No archived products.' : 'No products yet. Click New to add your first product.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                  ),
                )
              : _viewMode == 0
              ? _buildKanban()
              : _buildList(),
        ),
      ],
    );
  }

  Widget _buildKanban() {
    final items = _pagedProducts;
    return LayoutBuilder(
      builder: (ctx, c) {
        final cols = c.maxWidth >= 1100
            ? 4
            : c.maxWidth >= 820
            ? 3
            : c.maxWidth >= 560
            ? 2
            : 1;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 122,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => ProductKanbanCard(
            product: items[i],
            onTap: () => _openForm(items[i]),
            onToggleFavorite: () => _toggleFavorite(items[i]),
          ),
        );
      },
    );
  }

  Widget _buildList() {
    final items = _pagedProducts;
    return Container(
      color: AppTheme.surface,
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: AppTheme.borderLight),
        itemBuilder: (_, i) {
          final p = items[i];
          return ListTile(
            onTap: () => _openForm(p),
            leading: IconButton(
              onPressed: () => _toggleFavorite(p),
              icon: Icon(
                p.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: p.favorite ? AppTheme.warning : AppTheme.textMuted,
              ),
            ),
            title: Text(
              p.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
            subtitle: Text(
              [
                if (p.internalRef != null && p.internalRef!.isNotEmpty)
                  '[${p.internalRef}]',
                if (p.category != null && p.category!.isNotEmpty) p.category!,
              ].join(' · '),
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$ ${p.salesPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(width: 24),
                Text(
                  p.productType == 'GOODS'
                      ? (p.trackInventory
                            ? 'On hand: ${p.quantityOnHand.toStringAsFixed(2)}'
                            : 'Not tracked')
                      : p.productType,
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
