import '../../../core/state/app_stores.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../datasource/contacts_datasource.dart';
import '../models/contact_model.dart';
import '../utils/contact_csv_exporter.dart';
import '../widgets/contacts_card_grid_view.dart';
import '../widgets/contacts_table_view.dart';
import '../widgets/odoo_pager.dart';
import 'categories/category_section.dart';
import 'categories/contact_tags_page.dart';
import 'categories/countries_page.dart';
import 'categories/country_groups_page.dart';
import 'categories/industries_roles_page.dart';
import 'categories/regions_states_page.dart';
import 'contact_form_screen.dart';
import '../../../shared/widgets/reload_icon_button.dart';

class ContactsScreen extends StatefulWidget {
  final VoidCallback? onBackToApps;
  final List<Widget>? trailingActions;

  const ContactsScreen({
    super.key,
    this.onBackToApps,
    this.trailingActions,
  });

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _datasource = ContactsDatasource();
  final _searchController = TextEditingController();

  int _activeTab = 0; // 0 = Contacts, 1 = Categories
  CategorySection _activeCategorySection = CategorySection.contactTags;
  bool _isTableView = true;
  bool _isLoading = true;
  String _filterType = 'all';
  String? _error;
  List<ContactModel> _allActiveContacts = [];
  List<ContactModel> _archivedContacts = [];
  bool _archivedLoaded = false;
  List<ContactModel> _contacts = [];
  ContactModel? _editingContact;
  bool _showForm = false;
  static const int _pageSize = 40;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final q = _searchController.text.trim().toLowerCase();
    final source = _filterType == 'archived' ? _archivedContacts : _allActiveContacts;

    final filtered = source.where((c) {
      final matchesType = switch (_filterType) {
        'customer' => c.isCustomer,
        'supplier' => c.isSupplier,
        'company' => c.contactType.toUpperCase() == 'COMPANY',
        'person' => c.contactType.toUpperCase() == 'PERSON',
        'archived' => true,
        _ => true,
      };
      if (!matchesType) return false;

      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.phone?.toLowerCase().contains(q) ?? false) ||
          (c.mobile?.toLowerCase().contains(q) ?? false);
    }).toList();

    setState(() {
      _contacts = filtered;
      _currentPage = 0;
    });
  }

  Future<void> _loadContacts({bool archivedOnly = false}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      if (archivedOnly || _filterType == 'archived') {
        final data = await _datasource.getContacts(type: 'archived');
        if (!mounted) return;
        _archivedContacts = data;
        _archivedLoaded = true;
      } else {
        final data = await _datasource.getContacts(type: 'all');
        if (!mounted) return;
        _allActiveContacts = data;
      }
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _unarchive(ContactModel contact) async {
    if (contact.id == null) return;
    try {
      await _datasource.unarchiveContact(contact.id!);
      AppStores.markDirty(const [DataTopic.contacts, DataTopic.purchaseVendors]);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${contact.name} restored.'),
          backgroundColor: AppTheme.primaryBlue,
        ),
      );
      _loadContacts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }

  int get _totalPages =>
      _contacts.isEmpty ? 1 : ((_contacts.length - 1) ~/ _pageSize) + 1;

  List<ContactModel> get _pagedContacts {
    if (_contacts.isEmpty) return const [];
    final safePage = _currentPage.clamp(0, _totalPages - 1);
    final start = safePage * _pageSize;
    final end = (start + _pageSize).clamp(0, _contacts.length);
    if (start >= end) return const [];
    return _contacts.sublist(start, end);
  }

  String get _pageRangeLabel {
    if (_contacts.isEmpty) return '0 / 0';
    final safePage = _currentPage.clamp(0, _totalPages - 1);
    final start = (safePage * _pageSize) + 1;
    final end = ((safePage + 1) * _pageSize).clamp(1, _contacts.length);
    return '$start-$end / ${_contacts.length}';
  }

  int get _editingIndex {
    final current = _editingContact;
    if (current == null) return -1;
    if (current.id != null) {
      final byId = _contacts.indexWhere((c) => c.id == current.id);
      if (byId != -1) return byId;
    }
    return _contacts.indexOf(current);
  }

  void _navigateRecord(int delta) {
    final idx = _editingIndex;
    if (idx == -1) return;
    final nextIdx = idx + delta;
    if (nextIdx < 0 || nextIdx >= _contacts.length) return;
    setState(() {
      _editingContact = _contacts[nextIdx];
      _currentPage = nextIdx ~/ _pageSize;
    });
  }

  void _openForm([ContactModel? contact]) {
    setState(() {
      _editingContact = contact;
      _showForm = true;
    });
  }

  void _closeForm({bool reload = false, ContactModel? saved, int? removedId}) {
    setState(() {
      if (removedId != null) {
        _allActiveContacts.removeWhere((c) => c.id == removedId);
        _archivedContacts.removeWhere((c) => c.id == removedId);
      } else if (saved != null) {
        final target = saved.active ? _allActiveContacts : _archivedContacts;
        final other = saved.active ? _archivedContacts : _allActiveContacts;
        other.removeWhere((c) => c.id == saved.id);
        final idx = target.indexWhere((c) => c.id == saved.id);
        if (idx != -1) {
          target[idx] = saved;
        } else {
          target.insert(0, saved);
        }
      }
      _editingContact = null;
      _showForm = false;
    });
    if (reload) {
      _loadContacts();
    } else {
      _applyFilters();
    }
  }

  Widget _buildActiveCategoryPage() {
    switch (_activeCategorySection) {
      case CategorySection.contactTags:
        return ContactTagsPage(contacts: _contacts);
      case CategorySection.industries:
        return IndustriesRolesPage(contacts: _contacts);
      case CategorySection.countries:
        return CountriesPage(contacts: _contacts);
      case CategorySection.fedStates:
        return RegionsStatesPage(contacts: _contacts);
      case CategorySection.countryGroups:
        return CountryGroupsPage(contacts: _contacts);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.contacts_rounded,
          moduleTitle: 'Contacts',
          tabs: const ['Contacts', 'Categories'],
          activeTabIndex: _activeTab,
          onAppsPressed: widget.onBackToApps,
          trailingActions: [
            ReloadIconButton(onReload: _loadContacts),
            const SizedBox(width: 4),
            ...?widget.trailingActions,
          ],
          onTabSelected: (index) async {
            if (index == 1) {
              final selected = await showContactsCategoriesMenu(context);
              if (selected != null && mounted) {
                setState(() {
                  _activeTab = 1;
                  _activeCategorySection = selected;
                  _showForm = false;
                });
              }
            } else {
              setState(() {
                _activeTab = 0;
                _showForm = false;
              });
            }
          },
        ),
        Expanded(
          child: _activeTab == 0
              ? (_showForm
                  ? ContactFormScreen(
                      key: ValueKey(_editingContact?.id ?? 'new'),
                      existing: _editingContact,
                      datasource: _datasource,
                      onDone: _closeForm,
                      recordIndex: _editingIndex,
                      totalRecords: _contacts.length,
                      onPrevRecord: _editingIndex > 0
                          ? () => _navigateRecord(-1)
                          : null,
                      onNextRecord: (_editingIndex >= 0 &&
                              _editingIndex < _contacts.length - 1)
                          ? () => _navigateRecord(1)
                          : null,
                    )
                  : _buildContactsBody())
              : _buildActiveCategoryPage(),
        ),
      ],
    );
  }

  Widget _buildContactsBody() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('New',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 14),
              Text(
                'Contacts',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 2),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                offset: const Offset(0, 36),
                color: AppTheme.surface,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: AppTheme.borderLight),
                ),
                icon: Icon(Icons.settings_rounded,
                    size: 18, color: AppTheme.textDark),
                onSelected: (value) {
                  if (value == 'export') {
                    ContactCsvExporter.export(
                      context,
                      _contacts,
                      isArchivedView: _filterType == 'archived',
                    );
                  } else if (value == 'import') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Import records coming soon.'),
                        backgroundColor: AppTheme.primaryBlue,
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem<String>(
                    value: 'import',
                    child: Row(
                      children: [
                        Icon(Icons.download_rounded,
                            size: 18, color: AppTheme.textDark),
                        SizedBox(width: 10),
                        Text('Import records',
                            style: TextStyle(fontSize: 13.5)),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'export',
                    child: Row(
                      children: [
                        Icon(Icons.upload_rounded,
                            size: 18, color: AppTheme.textDark),
                        SizedBox(width: 10),
                        Text('Export All', style: TextStyle(fontSize: 13.5)),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 300,
                height: 38,
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _applyFilters(),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: TextStyle(
                        fontSize: 13.5, color: AppTheme.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilters();
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppTheme.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppTheme.borderLight),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              OdooPager(
                label: _pageRangeLabel,
                canPrev: _currentPage > 0,
                canNext: _currentPage < _totalPages - 1,
                onPrev: () => setState(() => _currentPage--),
                onNext: () => setState(() => _currentPage++),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _isTableView = true),
                      tooltip: 'List View',
                      icon: Icon(
                        Icons.view_list_rounded,
                        size: 20,
                        color: _isTableView
                            ? AppTheme.primaryBlue
                            : AppTheme.textMuted,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _isTableView = false),
                      tooltip: 'Card View',
                      icon: Icon(
                        Icons.grid_view_rounded,
                        size: 18,
                        color: !_isTableView
                            ? AppTheme.primaryBlue
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          color: AppTheme.bgTint,
          child: Wrap(
            spacing: 8,
            children: [
              _filterChip('all', 'All'),
              _filterChip('customer', 'Customers'),
              _filterChip('supplier', 'Suppliers'),
              _filterChip('company', 'Companies'),
              _filterChip('person', 'Individuals'),
              _filterChip('archived', 'Archived'),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!,
                              style: const TextStyle(color: AppTheme.danger)),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _loadContacts,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : _contacts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _filterType == 'archived'
                                    ? Icons.archive_outlined
                                    : Icons.contacts_outlined,
                                size: 48,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _filterType == 'archived'
                                    ? 'No archived contacts'
                                    : 'No contacts yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              if (_filterType != 'archived') ...[
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () => _openForm(),
                                  icon:
                                      const Icon(Icons.add_rounded, size: 18),
                                  label:
                                      const Text('Create your first contact'),
                                ),
                              ],
                            ],
                          ),
                        )
                      : (_isTableView
                          ? ContactsTableView(
                              contacts: _pagedContacts,
                              onOpenContact: _openForm,
                              onRestoreContact: _unarchive,
                            )
                          : ContactsCardGridView(
                              contacts: _pagedContacts,
                              onOpenContact: _openForm,
                              onRestoreContact: _unarchive,
                            )),
        ),
      ],
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _filterType == value;
    final isArchived = value == 'archived';
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() => _filterType = value);
        if (value == 'archived' && !_archivedLoaded) {
          _loadContacts(archivedOnly: true);
        } else {
          _applyFilters();
        }
      },
      selectedColor: isArchived
          ? AppTheme.danger.withValues(alpha: 0.12)
          : AppTheme.primaryBlue.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: selected
            ? (isArchived ? AppTheme.danger : AppTheme.primaryBlue)
            : AppTheme.textDark,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12.5,
      ),
    );
  }
}
