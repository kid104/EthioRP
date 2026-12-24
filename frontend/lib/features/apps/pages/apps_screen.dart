import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/app_module_model.dart';
import '../widgets/app_module_card.dart';
import '../widgets/app_module_info_dialog.dart';

class AppsScreen extends StatefulWidget {
  final List<AppModuleModel> modules;
  final ValueChanged<String> onToggleModule;
  final ValueChanged<int>? onOpenModule;

  const AppsScreen({
    super.key,
    required this.modules,
    required this.onToggleModule,
    this.onOpenModule,
  });

  @override
  State<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends State<AppsScreen> {
  final _searchCtrl = TextEditingController();
  bool _onlyAppsFilter = true;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppModuleModel> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.modules.where((m) {
      if (q.isEmpty) return true;
      return m.title.toLowerCase().contains(q) ||
          m.technicalName.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q);
    }).toList();
  }

  void _showLearnMore(AppModuleModel module) {
    showDialog(
      context: context,
      builder: (_) => AppModuleInfoDialog(
        module: module,
        onToggleActive: () => widget.onToggleModule(module.key),
        onOpen: module.shellIndex != null && widget.onOpenModule != null
            ? () => widget.onOpenModule!(module.shellIndex!)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Column(
      children: [
        // Top search / control bar matching Odoo-style Apps screen
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, size: 18, color: AppTheme.textMuted),
                        const SizedBox(width: 8),
                        if (_onlyAppsFilter)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlueLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.filter_alt_rounded, size: 13, color: AppTheme.primaryBlue),
                                const SizedBox(width: 4),
                                Text(
                                  'Apps',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => setState(() => _onlyAppsFilter = false),
                                  child: Icon(Icons.close_rounded, size: 13, color: AppTheme.primaryBlue),
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _query = v),
                            style: TextStyle(fontSize: 13.5, color: AppTheme.textDark),
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              hintStyle: TextStyle(color: AppTheme.textSubtle, fontSize: 13.5),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                items.isEmpty ? '0 / 0' : '1-${items.length} / ${widget.modules.length}',
                style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        // Cards grid
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    'No modules match your search.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 390,
                    mainAxisExtent: 128,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final m = items[i];
                    return AppModuleCard(
                      module: m,
                      onToggleActive: () => widget.onToggleModule(m.key),
                      onLearnMore: () => _showLearnMore(m),
                      onOpen: m.shellIndex != null && widget.onOpenModule != null
                          ? () => widget.onOpenModule!(m.shellIndex!)
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
