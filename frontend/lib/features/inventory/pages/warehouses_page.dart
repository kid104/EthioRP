import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/inventory_phase2a_datasource.dart';
import '../models/warehouse_models.dart';

class WarehousesPage extends StatefulWidget {
  final int resetToken;
  const WarehousesPage({super.key, this.resetToken = 0});

  @override
  State<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends State<WarehousesPage> {
  final _ds = InventoryPhase2aDatasource();
  List<WarehouseModel> _warehouses = [];
  bool _loading = true;
  bool _showArchived = false;

  // Form view state (replaces dialog popup)
  bool _showingForm = false;
  WarehouseModel? _selected;
  bool _saving = false;

  final _nameCtrl = TextEditingController();
  final _shortCtrl = TextEditingController();
  final _compCtrl = TextEditingController(text: 'EthioRP');
  final _addrCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant WarehousesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.resetToken != oldWidget.resetToken && _showingForm) {
      _closeForm();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shortCtrl.dispose();
    _compCtrl.dispose();
    _addrCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await _ds.fetchWarehouses(archived: _showArchived);
      if (mounted) setState(() => _warehouses = rows);
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openForm([WarehouseModel? existing]) {
    setState(() {
      _selected = existing;
      _nameCtrl.text = existing?.name ?? '';
      _shortCtrl.text = existing?.shortName ?? '';
      _compCtrl.text = existing?.companyName ?? 'EthioRP';
      _addrCtrl.text = existing?.address ?? '';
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
    if (_warehouses.isEmpty || _selected == null) return;
    final idx = _warehouses.indexWhere((w) => w.id == _selected!.id);
    if (idx == -1) return;
    final nextIdx = (idx + delta).clamp(0, _warehouses.length - 1);
    if (nextIdx != idx) {
      _openForm(_warehouses[nextIdx]);
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _shortCtrl.text.trim().isEmpty) {
      AppToast.info(context, 'Name and Short Name are required.');
      return;
    }
    setState(() => _saving = true);
    try {
      final model = WarehouseModel(
        id: _selected?.id,
        name: _nameCtrl.text.trim(),
        shortName: _shortCtrl.text.trim().toUpperCase(),
        companyName: _compCtrl.text.trim().isEmpty ? 'EthioRP' : _compCtrl.text.trim(),
        address: _addrCtrl.text.trim().isEmpty ? null : _addrCtrl.text.trim(),
        active: _selected?.active ?? true,
      );
      final saved = await _ds.saveWarehouse(model);
      if (!mounted) return;
      AppToast.success(context, 'Warehouse saved.');
      await _load();
      if (mounted) _closeForm();
    } catch (e) {
      if (mounted) AppToast.error(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleArchive(WarehouseModel w) async {
    if (w.id == null) return;
    try {
      await _ds.setWarehouseActive(w.id!, !w.active);
      if (mounted) {
        AppToast.success(context, w.active ? 'Warehouse archived.' : 'Warehouse restored.');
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
                'Warehouses',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textDark),
              ),
              const Spacer(),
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
              : _warehouses.isEmpty
                  ? Center(
                      child: Text(
                        _showArchived ? 'No archived warehouses.' : 'No warehouses yet. Click New to create one.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _warehouses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final w = _warehouses[i];
                        return Card(
                          color: AppTheme.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: AppTheme.borderLight),
                          ),
                          child: ListTile(
                            onTap: () => _openForm(w),
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.primaryBlueLight,
                              child: Text(
                                w.shortName,
                                style: const TextStyle(
                                  color: AppTheme.primaryBlue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              w.name,
                              style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${w.companyName}${w.address != null && w.address!.isNotEmpty ? ' • ${w.address}' : ''}',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                            ),
                            trailing: TextButton.icon(
                              onPressed: () => _toggleArchive(w),
                              icon: Icon(
                                w.active ? Icons.archive_outlined : Icons.unarchive_outlined,
                                size: 18,
                              ),
                              label: Text(w.active ? 'Archive' : 'Restore'),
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
    final currentIdx = _selected == null ? -1 : _warehouses.indexWhere((w) => w.id == _selected!.id);
    final total = _warehouses.length;
    final pagerLabel = currentIdx >= 0 ? '${currentIdx + 1} / $total' : 'New';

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
                      'Warehouses',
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
                        _selected?.name ?? 'New',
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
              // Smart button (Routes placeholder matching Odoo header)
              OutlinedButton.icon(
                onPressed: () => AppToast.info(context, 'Routes configuration coming soon.'),
                icon: Icon(Icons.sync_rounded, size: 16, color: AppTheme.primaryBlue),
                label: Text('Routes', style: TextStyle(color: AppTheme.textDark, fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.borderLight),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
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
                        'Warehouse',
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
                          hintText: 'e.g. Main Warehouse',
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
                          final leftCol = _formFieldRow(
                            label: 'Short Name',
                            controller: _shortCtrl,
                            hint: 'e.g. WH',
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
                                label: 'Address',
                                controller: _addrCtrl,
                                hint: 'Street / City',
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
          width: 120,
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
}
