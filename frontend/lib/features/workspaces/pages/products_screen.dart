
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../../inventory/models/product_model.dart';
import '../../inventory/pages/product_form_page.dart';
import '../../inventory/service/inventory_service.dart';

class ProductsScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const ProductsScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final InventoryService _service = InventoryService();

  List<ProductModel> _products = [];

  bool _loading = true;
  bool _archived = false;

  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }

    try {
      final rows = await _service.listProducts(
        query: _query,
        archived: _archived,
      );

      if (mounted) {
        setState(() {
          _products = rows;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _open([ProductModel? product]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductFormPage(
          initialProduct: product,
          service: _service,
        ),
      ),
    );

    if (mounted) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.inventory_2_rounded,
          moduleTitle: 'Products',
          tabs: const [],
          activeTabIndex: 0,
          onTabSelected: (_) {},
          onAppsPressed: widget.onMenuPressed ?? () {},
          trailingActions: widget.trailingActions,
        ),

        // Search and actions
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              SizedBox(
                width: 300,
                height: 40,
                child: TextField(
                  onChanged: (value) {
                    _query = value;
                    _load();
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                    ),
                    hintText: 'Search products and services',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              FilterChip(
                label: Text(
                  _archived ? 'Archived' : 'Active',
                ),
                selected: _archived,
                onSelected: (value) {
                  setState(() {
                    _archived = value;
                  });
                  _load();
                },
              ),

              const Spacer(),

              FilledButton.icon(
                onPressed: () => _open(),
                icon: const Icon(Icons.add),
                label: const Text('New Product'),
              ),
            ],
          ),
        ),

        // Products list
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _products.isEmpty
                  ? const Center(
                      child: Text(
                        'No products match your search.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: _products.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final product = _products[index];

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppTheme.primaryBlueLight,
                              child: Icon(
                                product.productType == 'SERVICE'
                                    ? Icons.design_services_outlined
                                    : Icons.inventory_2_outlined,
                                color: AppTheme.primaryBlue,
                              ),
                            ),

                            title: Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            subtitle: Text(
                              '${product.internalRef ?? 'No reference'} · '
                              '${product.category ?? 'Uncategorized'} · '
                              'On hand '
                              '${product.quantityOnHand.toStringAsFixed(2)}',
                            ),

                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'ETB ${product.salesPrice.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),

                                    Text(
                                      product.active
                                          ? 'Active'
                                          : 'Archived',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: product.active
                                            ? AppTheme.success
                                            : AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),

                                IconButton(
                                  tooltip: 'Edit product',
                                  onPressed: () => _open(product),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                  ),
                                ),
                              ],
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
