import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../models/product_model.dart';
import '../service/inventory_service.dart';
import '../widgets/product_kanban_card.dart';
import 'product_form_page.dart';

class InventoryScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget>? trailingActions;

  const InventoryScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions,
  });

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final InventoryService _service = InventoryService();
  final TextEditingController _searchCtrl = TextEditingController();

  int _activeTab = 2; // 0 = Overview, 1 = Operations, 2 = Products, 3 = Reporting, 4 = Configuration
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load products: $e')),
        );
      }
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
        builder: (_) => ProductFormPage(
          initialProduct: product,
          service: _service,
        ),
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
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update favorite: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.inventory_2_rounded,
          moduleTitle: 'Inventory',
          tabs: const ['Overview', 'Operations', 'Products', 'Reporting', 'Configuration'],
          activeTabIndex: _activeTab,
          onAppsPressed: widget.onMenuPressed,
          trailingActions: [
            IconButton(
              tooltip: 'Reload',
              onPressed: _loadProducts,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: AppTheme.textOnPrimary,
              ),
            ),
            const SizedBox(width: 4),
            ...?widget.trailingActions,
          ],
          onTabSelected: (index) => setState(() => _activeTab = index),
        ),
        Expanded(
          child: _activeTab == 2
              ? _buildProductsView()
              : Center(
                  child: Text(
                    'Coming soon — Products is active for Phase 1.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildProductsView() {
    return Column(
      children: [
        // Control bar matching Odoo Products screen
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
              Icon(Icons.settings_outlined, size: 16, color: AppTheme.textMuted),
              const SizedBox(width: 24),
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
                    color: _showArchived ? AppTheme.primaryBlue : AppTheme.textDark,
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
                        _showArchived
                            ? 'No archived products.'
                            : 'No products yet. Click New to add your first product.',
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
        separatorBuilder: (_, __) => Divider(height: 1, color: AppTheme.borderLight),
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
              style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark),
            ),
            subtitle: Text(
              [
                if (p.internalRef != null && p.internalRef!.isNotEmpty) '[${p.internalRef}]',
                if (p.category != null && p.category!.isNotEmpty) p.category!,
              ].join(' · '),
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$ ${p.salesPrice.toStringAsFixed(2)}',
                  style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark),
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
