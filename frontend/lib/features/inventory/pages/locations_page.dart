import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../models/warehouse_models.dart';

class LocationsPage extends StatefulWidget {
  final int resetToken;
  const LocationsPage({super.key, this.resetToken = 0});

  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocationsPageState extends State<LocationsPage> {
  final _ds = InventoryPhase2aDatasource();
  List<StockLocationModel> _locations = [];
  List<WarehouseModel> _warehouses = [];
  bool _loading = true;
  bool _showArchived = false;
  bool _internalOnly = false;

  // Form view state (replaces dialog popup)
  bool _showingForm = false;
  StockLocationModel? _selected;
  bool _saving = false;

  final _nameCtrl = TextEditingController();
  final _barcodeCtrl = TextEditingController();
  final _compCtrl = TextEditingController(text: 'EthioRP');
  String _locationType = 'INTERNAL';
  int? _warehouseId;
  int? _parentId;
  bool _scrapLocation = false;
  bool _returnLocation = false;

  static const _locationTypes = [
    'VIEW',
    'INTERNAL',
    'VENDOR',
    'CUSTOMER',
    'INVENTORY',
    'PRODUCTION',
    'TRANSIT',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LocationsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetToken != oldWidget.resetToken && _showingForm) {
      _closeForm();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _barcodeCtrl.dispose();
    _compCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _ds.fetchLocations(archived: _showArchived, internalOnly: _internalOnly),
        _ds.fetchWarehouses(),
      ]);
      if (mounted) {
        setState(() {
          _locations = results[0] as List<StockLocationModel>;
          _warehouses = results[1] as List<WarehouseModel>;
        });
      }
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openForm([StockLocationModel? existing]) {
    setState(() {
      _selected = existing;
      _nameCtrl.text = existing?.name ?? '';
      _barcodeCtrl.text = existing?.barcode ?? '';
      _compCtrl.text = 'EthioRP';
      _locationType = existing?.locationType ?? 'INTERNAL';
      _warehouseId = existing?.warehouseId;
      _parentId = existing?.parentId;
      _scrapLocation = existing?.scrapLocation ?? false;
      _returnLocation = existing?.returnLocation ?? false;
      _showingForm = true;
    });
  }

  void _closeForm() {
    setState(() {
      _showingForm = false;
      _selected = null;
    });
  }

  void _navigateRecord(int delta) {
    if (_locations.isEmpty || _selected == null) return;
    final idx = _locations.indexWhere((l) => l.id == _selected!.id);
    if (idx == -1) return;
    final nextIdx = (idx + delta).clamp(0, _locations.length - 1);
    if (nextIdx != idx) {
      _openForm(_locations[nextIdx]);
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      AppToast.info(context, 'Location Name is required.');
      return;
    }
    setState(() => _saving = true);
    try {
      final model = StockLocationModel(
        id: _selected?.id,
        name: _nameCtrl.text.trim(),
        fullName: _selected?.fullName ?? _nameCtrl.text.trim(),
        locationType: _locationType,
        warehouseId: _warehouseId,
        parentId: _parentId,
        barcode: _barcodeCtrl.text.trim().isEmpty ? null : _barcodeCtrl.text.trim(),
        scrapLocation: _scrapLocation,
        returnLocation: _returnLocation,
        active: _selected?.active ?? true,
      );
      final saved = await _ds.saveLocation(model);
      if (!mounted) return;
      AppToast.success(context, 'Location saved.');
      await _load();
      if (mounted) _closeForm();
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleArchive(StockLocationModel l) async {
    if (l.id == null) return;
    try {
      await _ds.setLocationActive(l.id!, !l.active);
      if (mounted) {
        AppToast.success(context, l.active ? 'Location archived.' : 'Location restored.');
      }
      await _load();
      if (mounted && _showingForm) _closeForm();
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return _showingForm ? _buildFormView() : _buildListView();
  }

  Widget _buildListView() {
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
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: const Text('New'),
              ),
              const SizedBox(width: 12),
              Text(
                'Locations',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark),
              ),
              const Spacer(),
              FilterChip(
                label: const Text('Internal Only', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                selected: _internalOnly,
                onSelected: (v) {
                  setState(() => _internalOnly = v);
                  _load();
                },
                selectedColor: AppTheme.primaryBlueLight,
                checkmarkColor: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 8),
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
                  _load();
                },
                selectedColor: AppTheme.primaryBlueLight,
                checkmarkColor: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Reload',
                icon: Icon(Icons.refresh_rounded, color: AppTheme.textDark),
                onPressed: _load,
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _locations.isEmpty
                  ? Center(
                      child: Text(
                        _showArchived ? 'No archived locations.' : 'No locations yet. Click New to create one.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _locations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final loc = _locations[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: AppTheme.borderLight),
                          ),
                          child: ListTile(
                            onTap: () => _openForm(loc),
                            leading: Icon(
                              loc.locationType == 'INTERNAL'
                                  ? Icons.warehouse_rounded
                                  : Icons.folder_outlined,
                              color: AppTheme.primaryBlue,
                            ),
                            title: Text(
                              loc.fullName,
                              style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              'Type: ${loc.locationType}${loc.barcode != null ? ' • Barcode: ${loc.barcode}' : ''}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFormView() {
    final currentIdx = _selected == null ? -1 : _locations.indexWhere((l) => l.id == _selected!.id);
    final total = _locations.length;
    final pagerLabel = currentIdx >= 0 ? '${currentIdx + 1} / $total' : 'New';
    final parentCandidates = _locations.where((l) => l.id != _selected?.id).toList();

    return Column(
      children: [
        // Odoo-style breadcrumb + action bar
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
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  side: BorderSide(color: AppTheme.borderLight),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: const Text('New', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: _closeForm,
                    child: Text(
                      'Locations',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selected?.fullName ?? 'New',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (_selected != null)
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          icon: Icon(Icons.settings_rounded, size: 16, color: AppTheme.textDark),
                          onSelected: (v) {
                            if (v == 'archive' && _selected != null) {
                              _toggleArchive(_selected!);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'archive',
                              child: Text(_selected!.active ? 'Archive' : 'Restore'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: AppTheme.textOnPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save'),
              ),
              const SizedBox(width: 12),
              Text(pagerLabel, style: TextStyle(fontSize: 13, color: AppTheme.textDark)),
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
                      onPressed: currentIdx > 0 ? () => _navigateRecord(-1) : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Container(width: 1, height: 20, color: AppTheme.borderLight),
                    IconButton(
                      iconSize: 18,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      onPressed: (currentIdx >= 0 && currentIdx < total - 1) ? () => _navigateRecord(1) : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Form sheet body
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Location Name',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameCtrl,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textDark,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Stock',
                          border: InputBorder.none,
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.transparent),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                          ),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 6),
                        ),
                      ),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final twoCol = constraints.maxWidth >= 640;
                          final leftCol = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _dropdownRow<int?>(
                                label: 'Parent Location',
                                value: _parentId,
                                items: [
                                  const DropdownMenuItem<int?>(value: null, child: Text('None')),
                                  ...parentCandidates.map(
                                    (l) => DropdownMenuItem<int?>(value: l.id, child: Text(l.fullName)),
                                  ),
                                ],
                                onChanged: (v) => setState(() => _parentId = v),
                              ),
                              const SizedBox(height: 12),
                              _dropdownRow<String>(
                                label: 'Location Type',
                                value: _locationType,
                                items: _locationTypes
                                    .map((t) => DropdownMenuItem<String>(value: t, child: Text(t)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _locationType = v);
                                },
                              ),
                              const SizedBox(height: 12),
                              _dropdownRow<int?>(
                                label: 'Warehouse',
                                value: _warehouseId,
                                items: [
                                  const DropdownMenuItem<int?>(value: null, child: Text('None')),
                                  ..._warehouses.map(
                                    (w) => DropdownMenuItem<int?>(value: w.id, child: Text(w.name)),
                                  ),
                                ],
                                onChanged: (v) => setState(() => _warehouseId = v),
                              ),
                            ],
                          );
                          final rightCol = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _formFieldRow(
                                label: 'Company',
                                controller: _compCtrl,
                                hint: 'EthioRP',
                                textColor: AppTheme.primaryBlue,
                              ),
                              const SizedBox(height: 12),
                              _formFieldRow(
                                label: 'Barcode',
                                controller: _barcodeCtrl,
                                hint: 'Optional',
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const SizedBox(width: 130),
                                  Checkbox(
                                    value: _scrapLocation,
                                    onChanged: (v) => setState(() => _scrapLocation = v ?? false),
                                  ),
                                  const Text('Is a Scrap Location?'),
                                ],
                              ),
                              Row(
                                children: [
                                  const SizedBox(width: 130),
                                  Checkbox(
                                    value: _returnLocation,
                                    onChanged: (v) => setState(() => _returnLocation = v ?? false),
                                  ),
                                  const Text('Is a Return Location?'),
                                ],
                              ),
                            ],
                          );
                          if (!twoCol) {
                            return Column(
                              children: [
                                leftCol,
                                const SizedBox(height: 12),
                                rightCol,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: leftCol),
                              const SizedBox(width: 48),
                              Expanded(child: rightCol),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _formFieldRow({
    required String label,
    required TextEditingController controller,
    String? hint,
    Color? textColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 13.5,
              color: textColor ?? AppTheme.textDark,
            ),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppTheme.primaryBlue, width: 1.2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dropdownRow<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ),
        Expanded(
          child: DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            isDense: true,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 6),
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.transparent),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppTheme.primaryBlue, width: 1.2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
