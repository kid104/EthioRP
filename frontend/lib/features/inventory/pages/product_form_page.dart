import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/fullscreen_image_viewer.dart';
import '../models/product_model.dart';
import '../service/inventory_service.dart';
import '../widgets/product_kanban_card.dart';

class ProductFormPage extends StatefulWidget {
  final ProductModel? initialProduct;
  final InventoryService service;

  const ProductFormPage({
    super.key,
    this.initialProduct,
    required this.service,
  });

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _refCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _salesTaxCtrl;
  late final TextEditingController _purchaseTaxCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _variantsCtrl;

  String _productType = 'GOODS';
  String _invoicingPolicy = 'Delivered quantities';
  bool _canSell = true;
  bool _canPurchase = true;
  bool _trackInventory = true;
  String _trackingMethod = 'BY_QUANTITY';
  bool _favorite = false;
  String? _imageUrl;
  String? _busyAction; // 'save', 'archive', 'delete'
  bool get _saving => _busyAction != null;
  int _activeTab = 0; // 0 = General Info, 1 = Attributes & Variants, 2 = Sales, 3 = Prices, 4 = Inventory

  @override
  void initState() {
    super.initState();
    final p = widget.initialProduct;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _refCtrl = TextEditingController(text: p?.internalRef ?? '');
    _priceCtrl = TextEditingController(
      text: p != null ? p.salesPrice.toStringAsFixed(2) : '0.00',
    );
    _costCtrl = TextEditingController(
      text: p != null ? p.costPrice.toStringAsFixed(2) : '0.00',
    );
    _qtyCtrl = TextEditingController(
      text: p != null ? p.quantityOnHand.toStringAsFixed(2) : '0.00',
    );
    _salesTaxCtrl = TextEditingController(text: p?.salesTaxes ?? '');
    _purchaseTaxCtrl = TextEditingController(text: p?.purchaseTaxes ?? '');
    _categoryCtrl = TextEditingController(text: p?.category ?? '');
    _companyCtrl = TextEditingController(text: p?.companyName ?? '');
    _notesCtrl = TextEditingController(text: p?.internalNotes ?? '');
    _variantsCtrl = TextEditingController(text: '${p?.variantCount ?? 1}');

    _productType = p?.productType ?? 'GOODS';
    _invoicingPolicy = p?.invoicingPolicy ?? 'Delivered quantities';
    _canSell = p?.canSell ?? true;
    _canPurchase = p?.canPurchase ?? true;
    _trackInventory = p?.trackInventory ?? true;
    _trackingMethod = p?.trackingMethod ?? 'BY_QUANTITY';
    _favorite = p?.favorite ?? false;
    _imageUrl = p?.imageUrl;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _refCtrl, _priceCtrl, _costCtrl, _qtyCtrl,
      _salesTaxCtrl, _purchaseTaxCtrl, _categoryCtrl, _companyCtrl,
      _notesCtrl, _variantsCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    final ext = (file.extension ?? 'png').toLowerCase();
    final mime = ext == 'jpg' ? 'jpeg' : ext;
    setState(() => _imageUrl = 'data:image/$mime;base64,${base64Encode(bytes)}');
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busyAction = 'save');
    try {
      final payload = ProductModel(
        id: widget.initialProduct?.id,
        name: _nameCtrl.text.trim(),
        internalRef: _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
        productType: _productType,
        canSell: _canSell,
        canPurchase: _canPurchase,
        invoicingPolicy: _invoicingPolicy,
        trackInventory: _productType == 'GOODS' ? _trackInventory : false,
        trackingMethod: (_productType == 'GOODS' && _trackInventory) ? _trackingMethod : null,
        salesPrice: double.tryParse(_priceCtrl.text.trim()) ?? 0,
        costPrice: double.tryParse(_costCtrl.text.trim()) ?? 0,
        quantityOnHand: double.tryParse(_qtyCtrl.text.trim()) ?? 0,
        salesTaxes: _salesTaxCtrl.text.trim().isEmpty ? null : _salesTaxCtrl.text.trim(),
        purchaseTaxes: _purchaseTaxCtrl.text.trim().isEmpty ? null : _purchaseTaxCtrl.text.trim(),
        category: _categoryCtrl.text.trim().isEmpty ? null : _categoryCtrl.text.trim(),
        companyName: _companyCtrl.text.trim().isEmpty ? null : _companyCtrl.text.trim(),
        imageUrl: _imageUrl,
        internalNotes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        favorite: _favorite,
        variantCount: int.tryParse(_variantsCtrl.text.trim()) ?? 1,
        active: widget.initialProduct?.active ?? true,
      );
      final saved = await widget.service.saveProduct(payload);
      if (mounted) {
        AppToast.success(context, 'Product saved successfully.');
        Navigator.of(context).pop({'saved': saved});
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Save failed: $e');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _toggleArchive() async {
    final p = widget.initialProduct;
    if (p?.id == null) return;
    final willArchive = p!.active;
    setState(() => _busyAction = 'archive');
    try {
      if (willArchive) {
        await widget.service.archiveProduct(p.id!);
      } else {
        await widget.service.restoreProduct(p.id!);
      }
      if (!mounted) return;
      AppToast.info(context, willArchive ? 'Product archived.' : 'Product restored.');
      Navigator.of(context).pop({'removedId': p.id});
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Status update failed: $e');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _confirmDelete() async {
    final p = widget.initialProduct;
    if (p?.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(
          'Delete Product Permanently?',
          style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently remove ${p!.name}. This action cannot be undone.',
          style: TextStyle(color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: AppTheme.textOnPrimary,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busyAction = 'delete');
    try {
      await widget.service.deleteProduct(p!.id!);
      if (!mounted) return;
      AppToast.info(context, 'Product deleted permanently.');
      Navigator.of(context).pop({'removedId': p.id});
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Delete failed: $e');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Widget _buildAppBarAction({
    required String label,
    required String loadingLabel,
    required IconData icon,
    required bool isActive,
    required bool isAnyBusy,
    required VoidCallback onPressed,
    Color? activeBgColor,
  }) {
    final bg = activeBgColor ?? AppTheme.primaryBlueDark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Material(
        color: isActive ? bg.withValues(alpha: 0.9) : AppTheme.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: isAnyBusy ? null : onPressed,
          borderRadius: BorderRadius.circular(6),
          splashColor: AppTheme.shadowBlack.withValues(alpha: 0.28),
          highlightColor: AppTheme.shadowBlack.withValues(alpha: 0.2),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isActive)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.textOnPrimary,
                    ),
                  )
                else
                  Icon(icon, color: AppTheme.textOnPrimary, size: 18),
                const SizedBox(width: 6),
                Text(
                  isActive ? loadingLabel : label,
                  style: TextStyle(
                    color: isAnyBusy && !isActive
                        ? AppTheme.textOnPrimary.withValues(alpha: 0.5)
                        : AppTheme.textOnPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialProduct != null;
    final preview = productImageProvider(_imageUrl);

    return Scaffold(
      backgroundColor: AppTheme.bgTint,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.textOnPrimary,
        title: Text(isEdit ? widget.initialProduct!.name : 'New Product'),
        actions: [
          if (isEdit && widget.initialProduct?.id != null) ...[
            _buildAppBarAction(
              label: widget.initialProduct!.active ? 'Archive' : 'Restore',
              loadingLabel: widget.initialProduct!.active ? 'Archiving...' : 'Restoring...',
              icon: widget.initialProduct!.active
                  ? Icons.archive_outlined
                  : Icons.unarchive_outlined,
              isActive: _busyAction == 'archive',
              isAnyBusy: _saving,
              onPressed: _toggleArchive,
              activeBgColor: AppTheme.warningDark,
            ),
            _buildAppBarAction(
              label: 'Delete',
              loadingLabel: 'Deleting...',
              icon: Icons.delete_forever_outlined,
              isActive: _busyAction == 'delete',
              isAnyBusy: _saving,
              onPressed: _confirmDelete,
              activeBgColor: AppTheme.dangerDark,
            ),
          ],
          _buildAppBarAction(
            label: 'Save',
            loadingLabel: 'Saving...',
            icon: Icons.save_outlined,
            isActive: _busyAction == 'save',
            isAnyBusy: _saving,
            onPressed: _save,
            activeBgColor: AppTheme.primaryBlueDark,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Product label, star + name, checkboxes, image box
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Product',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => setState(() => _favorite = !_favorite),
                                    icon: Icon(
                                      _favorite
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: _favorite
                                          ? AppTheme.warning
                                          : AppTheme.textMuted,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _nameCtrl,
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textDark,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: 'e.g. Acoustic Bloc Screens',
                                        border: UnderlineInputBorder(),
                                      ),
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? 'Product name is required'
                                              : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _canSell,
                                    activeColor: AppTheme.primaryBlue,
                                    onChanged: (v) =>
                                        setState(() => _canSell = v ?? true),
                                  ),
                                  Text('Sales', style: TextStyle(color: AppTheme.textDark)),
                                  const SizedBox(width: 16),
                                  Checkbox(
                                    value: _canPurchase,
                                    activeColor: AppTheme.primaryBlue,
                                    onChanged: (v) =>
                                        setState(() => _canPurchase = v ?? true),
                                  ),
                                  Text('Purchase', style: TextStyle(color: AppTheme.textDark)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Column(
                          children: [
                            InkWell(
                              onTap: preview != null
                                  ? () => FullscreenImageViewer.open(
                                        context,
                                        imageProvider: preview,
                                        title: _nameCtrl.text.trim(),
                                      )
                                  : _pickImage,
                              child: Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceMuted,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppTheme.borderLight),
                                  image: preview != null
                                      ? DecorationImage(
                                          image: preview,
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: preview == null
                                    ? Icon(
                                        Icons.add_a_photo_outlined,
                                        color: AppTheme.textMuted,
                                        size: 28,
                                      )
                                    : null,
                              ),
                            ),
                            if (preview != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: _pickImage,
                                    child: const Text('Change', style: TextStyle(fontSize: 11)),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove image',
                                    icon: Icon(Icons.close, size: 15, color: AppTheme.danger),
                                    onPressed: () => setState(() => _imageUrl = null),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Tabs matching Odoo Product Form
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _tabChip('General Information', 0),
                          _tabChip('Attributes & Variants', 1),
                          _tabChip('Sales', 2),
                          _tabChip('Prices', 3),
                          _tabChip('Inventory', 4),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: AppTheme.borderLight),
                    const SizedBox(height: 24),

                    if (_activeTab == 0) _buildGeneralInfo(),
                    if (_activeTab == 1) _buildVariantsTab(),
                    if (_activeTab == 2) _buildSimpleNoteTab('Sales configuration will be connected in the Sales module.'),
                    if (_activeTab == 3) _buildPricesTab(),
                    if (_activeTab == 4) _buildInventoryTab(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabChip(String label, int index) {
    final active = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppTheme.primaryBlue : AppTheme.transparent,
              width: 2.5,
            ),
          ),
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

  Widget _buildGeneralInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (ctx, c) {
            final isWide = c.maxWidth > 680;
            final left = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _labeledRow(
                  'Product Type',
                  Wrap(
                    spacing: 12,
                    children: [
                      _typeRadio('Goods', 'GOODS'),
                      _typeRadio('Service', 'SERVICE'),
                      _typeRadio('Combo', 'COMBO'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _labeledRow(
                  'Invoicing Policy',
                  DropdownButtonFormField<String>(
                    value: _invoicingPolicy,
                    isDense: true,
                    decoration: const InputDecoration(border: UnderlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'Delivered quantities', child: Text('Delivered quantities')),
                      DropdownMenuItem(value: 'Ordered quantities', child: Text('Ordered quantities')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _invoicingPolicy = v);
                    },
                  ),
                ),
                if (_productType == 'GOODS') ...[
                  const SizedBox(height: 14),
                  _labeledRow(
                    'Track Inventory',
                    Row(
                      children: [
                        Checkbox(
                          value: _trackInventory,
                          activeColor: AppTheme.primaryBlue,
                          onChanged: (v) => setState(() => _trackInventory = v ?? true),
                        ),
                        Expanded(
                          child: Text(
                            _trackInventory
                                ? 'Tracked in warehouse'
                                : 'Not tracked',
                            style: TextStyle(color: AppTheme.textDark, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_trackInventory) ...[
                    const SizedBox(height: 14),
                    _labeledRow(
                      'Tracking Method',
                      DropdownButtonFormField<String>(
                        value: _trackingMethod,
                        isDense: true,
                        decoration: const InputDecoration(border: UnderlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'BY_QUANTITY', child: Text('By Quantity')),
                          DropdownMenuItem(value: 'BY_LOTS', child: Text('By Lots')),
                          DropdownMenuItem(value: 'BY_SERIAL', child: Text('By Unique Serial Number')),
                        ],
                        onChanged: (v) {
                          if (v == null || v == _trackingMethod) return;
                          final isExisting = widget.initialProduct?.id != null;
                          setState(() => _trackingMethod = v);
                          if (isExisting) {
                            AppToast.info(
                              context,
                              'Changing tracking method affects future stock moves and counts.',
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    _labeledRow(
                      'Quantity On Hand',
                      TextFormField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(border: UnderlineInputBorder()),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 140),
                      child: Text(
                        'Quantities and storage locations are not tracked for this product.',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 14),
                _labeledRow(
                  'Internal Ref',
                  TextFormField(
                    controller: _refCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. FURN_5555',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ),
              ],
            );

            final right = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _labeledRow(
                  'Sales Price',
                  TextFormField(
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      prefixText: '\$ ',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledRow(
                  'Sales Taxes',
                  TextFormField(
                    controller: _salesTaxCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. 15% VAT',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledRow(
                  'Purchase Taxes',
                  TextFormField(
                    controller: _purchaseTaxCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. 15% VAT',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledRow(
                  'Category',
                  TextFormField(
                    controller: _categoryCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Furniture / Office',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _labeledRow(
                  'Company',
                  TextFormField(
                    controller: _companyCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Visible to all',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ),
              ],
            );

            if (!isWide) {
              return Column(children: [left, const SizedBox(height: 20), right]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                const SizedBox(width: 48),
                Expanded(child: right),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        Text(
          'INTERNAL NOTES',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
        ),
        Divider(color: AppTheme.borderLight),
        TextFormField(
          controller: _notesCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'This note is only for internal purposes.',
            hintStyle: TextStyle(color: AppTheme.textSubtle),
            border: InputBorder.none,
          ),
        ),
      ],
    );
  }

  Widget _buildVariantsTab() {
    return _labeledRow(
      'Variant Count',
      SizedBox(
        width: 140,
        child: TextFormField(
          controller: _variantsCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(border: UnderlineInputBorder()),
        ),
      ),
    );
  }

  Widget _buildPricesTab() {
    return _labeledRow(
      'Cost Price',
      SizedBox(
        width: 220,
        child: TextFormField(
          controller: _costCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: '\$ ',
            border: UnderlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryTab() {
    return _buildSimpleNoteTab(
      'Warehouses, receipts, deliveries, and stock adjustments will be added in Phase 2.',
    );
  }

  Widget _buildSimpleNoteTab(String msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(msg, style: TextStyle(color: AppTheme.textMuted, fontSize: 13.5)),
    );
  }

  Widget _typeRadio(String label, String value) {
    return InkWell(
      onTap: () => setState(() => _productType = value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radio<String>(
            value: value,
            groupValue: _productType,
            activeColor: AppTheme.primaryBlue,
            onChanged: (v) {
              if (v != null) setState(() => _productType = v);
            },
          ),
          Text(label, style: TextStyle(color: AppTheme.textDark, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _labeledRow(String label, Widget field) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ),
        Expanded(child: field),
      ],
    );
  }
}
