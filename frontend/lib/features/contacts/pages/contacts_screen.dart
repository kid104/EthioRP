import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/module_top_bar.dart';
import '../datasource/contacts_datasource.dart';
import '../models/contact_model.dart';

class ContactsScreen extends StatefulWidget {
  final VoidCallback? onBackToApps;

  const ContactsScreen({super.key, this.onBackToApps});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _datasource = ContactsDatasource();
  final _searchController = TextEditingController();

  int _activeTab = 0; // 0 = Contacts, 1 = Configuration
  bool _isTableView = true;
  bool _isLoading = true;
  String _filterType = 'all';
  String? _error;
  List<ContactModel> _contacts = [];
  ContactModel? _editingContact;
  bool _showForm = false;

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

  Future<void> _loadContacts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _datasource.getContacts(
        query: _searchController.text.trim(),
        type: _filterType,
      );
      if (!mounted) return;
      setState(() => _contacts = data);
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
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  void _openForm([ContactModel? contact]) {
    setState(() {
      _editingContact = contact;
      _showForm = true;
    });
  }

  void _closeForm({bool reload = false}) {
    setState(() {
      _editingContact = null;
      _showForm = false;
    });
    if (reload) _loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.contacts_rounded,
          moduleTitle: 'Contacts',
          tabs: const ['Contacts', 'Configuration'],
          activeTabIndex: _activeTab,
          onAppsPressed: widget.onBackToApps,
          onTabSelected: (index) {
            setState(() {
              _activeTab = index;
              _showForm = false;
            });
          },
        ),
        Expanded(
          child: _activeTab == 0
              ? (_showForm
                  ? _ContactFormView(
                      existing: _editingContact,
                      datasource: _datasource,
                      onDone: _closeForm,
                    )
                  : _buildContactsBody())
              : _buildConfigurationView(),
        ),
      ],
    );
  }

  Widget _buildContactsBody() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: () => _openForm(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('New', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 14),
              const Text(
                'Contacts',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 300,
                height: 38,
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _loadContacts(),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              _loadContacts();
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppTheme.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppTheme.borderLight),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${_contacts.length} records',
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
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
                        color: _isTableView ? AppTheme.primaryBlue : AppTheme.textMuted,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _isTableView = false),
                      tooltip: 'Card View',
                      icon: Icon(
                        Icons.grid_view_rounded,
                        size: 18,
                        color: !_isTableView ? AppTheme.primaryBlue : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Filter chips row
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
                          Text(_error!, style: const TextStyle(color: Colors.red)),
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
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              if (_filterType != 'archived') ...[
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () => _openForm(),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('Create your first contact'),
                                ),
                              ],
                            ],
                          ),
                        )
                      : (_isTableView ? _buildTableView() : _buildCardGridView()),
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
        _loadContacts();
      },
      selectedColor: isArchived
          ? const Color(0xFFDC2626).withValues(alpha: 0.12)
          : AppTheme.primaryBlue.withValues(alpha: 0.14),
      labelStyle: TextStyle(
        color: selected
            ? (isArchived ? const Color(0xFFDC2626) : AppTheme.primaryBlue)
            : AppTheme.textDark,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12.5,
      ),
    );
  }

  ImageProvider? _imageProviderFromValue(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    if (value.startsWith('data:image')) {
      try {
        final commaIdx = value.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(value.substring(commaIdx + 1));
          return MemoryImage(bytes);
        }
      } catch (_) {
        return null;
      }
    }
    return NetworkImage(value);
  }

  Widget _buildAvatar(ContactModel c, {double radius = 14}) {
    final provider = _imageProviderFromValue(c.imageUrl);
    return CircleAvatar(
      radius: radius,
      backgroundColor: c.contactType == 'COMPANY'
          ? const Color(0xFF84A93C)
          : AppTheme.primaryBlue.withValues(alpha: 0.15),
      backgroundImage: provider,
      onBackgroundImageError: provider != null ? (_, __) {} : null,
      child: provider != null
          ? null
          : Text(
              c.initials,
              style: TextStyle(
                fontSize: radius * 0.72,
                fontWeight: FontWeight.w700,
                color: c.contactType == 'COMPANY'
                    ? Colors.white
                    : AppTheme.primaryBlue,
              ),
            ),
    );
  }

  Widget _buildTableView() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      height: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columnSpacing: 24,
                  headingRowColor: WidgetStateProperty.all(AppTheme.bgTint),
                  columns: const [
                    DataColumn(label: Text('Name', style: TextStyle(fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('Phone', style: TextStyle(fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('TIN', style: TextStyle(fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('Country', style: TextStyle(fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('Tags', style: TextStyle(fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w700))),
                  ],
                  rows: _contacts.map((c) {
                    return DataRow(
                      onSelectChanged: (_) => _openForm(c),
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAvatar(c, radius: 14),
                              const SizedBox(width: 10),
                              Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        DataCell(Text(c.email ?? '')),
                        DataCell(Text(c.phone ?? c.mobile ?? '')),
                        DataCell(Text(c.tinNumber ?? '')),
                        DataCell(Text(c.country)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!c.active)
                                _tagBadge('Archived', const Color(0xFFDC2626)),
                              if (c.isCustomer)
                                _tagBadge('Customer', const Color(0xFF2563EB)),
                              if (c.isSupplier)
                                _tagBadge('Supplier', const Color(0xFFD97706)),
                            ],
                          ),
                        ),
                        DataCell(
                          c.active
                              ? IconButton(
                                  tooltip: 'Edit',
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: () => _openForm(c),
                                )
                              : TextButton.icon(
                                  onPressed: () => _unarchive(c),
                                  icon: const Icon(Icons.unarchive_outlined, size: 16),
                                  label: const Text('Restore'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppTheme.primaryBlue,
                                  ),
                                ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 340,
        mainAxisExtent: 140,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: _contacts.length,
      itemBuilder: (context, i) {
        final c = _contacts[i];
        return InkWell(
          onTap: () => _openForm(c),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatar(c, radius: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                      ),
                      if (c.email != null && c.email!.isNotEmpty)
                        Text(
                          c.email!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                        ),
                      if (c.phone != null && c.phone!.isNotEmpty)
                        Text(
                          c.phone!,
                          style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                        ),
                      const Spacer(),
                      Row(
                        children: [
                          if (!c.active)
                            _tagBadge('Archived', const Color(0xFFDC2626)),
                          if (c.isCustomer)
                            _tagBadge('Customer', const Color(0xFF2563EB)),
                          if (c.isSupplier)
                            _tagBadge('Supplier', const Color(0xFFD97706)),
                          const Spacer(),
                          if (!c.active)
                            TextButton(
                              onPressed: () => _unarchive(c),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                minimumSize: const Size(0, 28),
                              ),
                              child: const Text('Restore', style: TextStyle(fontSize: 12)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tagBadge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildConfigurationView() {
    return const Center(
      child: Text(
        'Contacts Configuration — tags, regions, and bank accounts will appear here.',
        style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
      ),
    );
  }
}

class _ContactFormView extends StatefulWidget {
  final ContactModel? existing;
  final ContactsDatasource datasource;
  final void Function({bool reload}) onDone;

  const _ContactFormView({
    this.existing,
    required this.datasource,
    required this.onDone,
  });

  @override
  State<_ContactFormView> createState() => _ContactFormViewState();
}

class _ContactFormViewState extends State<_ContactFormView> {
  final _formKey = GlobalKey<FormState>();
  late String _contactType;
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _mobileCtrl;
  late TextEditingController _websiteCtrl;
  late TextEditingController _jobCtrl;
  late TextEditingController _tinCtrl;
  late TextEditingController _streetCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _regionCtrl;
  late TextEditingController _countryCtrl;
  late TextEditingController _notesCtrl;
  late bool _isCustomer;
  late bool _isSupplier;

  String? _imageDataUri;
  Uint8List? _imageBytes;
  bool _saving = false;
  int _activeSubTab = 0; // 0 = Contacts, 1 = Sales & Purchase, 2 = Invoicing, 3 = Partner Assignment, 4 = Notes

  static const _subTabs = [
    'Contacts',
    'Sales & Purchase',
    'Invoicing',
    'Partner Assignment',
    'Notes',
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _contactType = c?.contactType ?? 'PERSON';
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _mobileCtrl = TextEditingController(text: c?.mobile ?? '');
    _websiteCtrl = TextEditingController(text: c?.website ?? '');
    _jobCtrl = TextEditingController(text: c?.jobTitle ?? '');
    _tinCtrl = TextEditingController(text: c?.tinNumber ?? '');
    _streetCtrl = TextEditingController(text: c?.street ?? '');
    _cityCtrl = TextEditingController(text: c?.city ?? '');
    _regionCtrl = TextEditingController(text: c?.region ?? 'Addis Ababa');
    _countryCtrl = TextEditingController(text: c?.country ?? 'Ethiopia');
    _notesCtrl = TextEditingController(text: c?.notes ?? '');
    _isCustomer = c?.isCustomer ?? false;
    _isSupplier = c?.isSupplier ?? false;

    _imageDataUri = c?.imageUrl;
    if (_imageDataUri != null && _imageDataUri!.startsWith('data:image')) {
      try {
        final idx = _imageDataUri!.indexOf(',');
        if (idx != -1) {
          _imageBytes = base64Decode(_imageDataUri!.substring(idx + 1));
        }
      } catch (_) {
        _imageBytes = null;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _mobileCtrl.dispose();
    _websiteCtrl.dispose();
    _jobCtrl.dispose();
    _tinCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _regionCtrl.dispose();
    _countryCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final files = await FilePicker.pickFiles(
      type: FileType.image,
    );
    if (files.isEmpty) return;

    final file = files.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;

    if (bytes.length > 2 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose an image smaller than 2 MB.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    final ext = (file.extension ?? 'png').toLowerCase();
    final mime = switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/png',
    };

    setState(() {
      _imageBytes = bytes;
      _imageDataUri = 'data:$mime;base64,${base64Encode(bytes)}';
    });
  }

  void _removeImage() {
    setState(() {
      _imageBytes = null;
      _imageDataUri = null;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final payload = ContactModel(
        id: widget.existing?.id,
        name: _nameCtrl.text.trim(),
        contactType: _contactType,
        imageUrl: _imageDataUri,
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        mobile: _mobileCtrl.text.trim(),
        website: _websiteCtrl.text.trim(),
        jobTitle: _jobCtrl.text.trim(),
        tinNumber: _tinCtrl.text.trim(),
        street: _streetCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        region: _regionCtrl.text.trim(),
        country: _countryCtrl.text.trim().isEmpty ? 'Ethiopia' : _countryCtrl.text.trim(),
        isCustomer: _isCustomer,
        isSupplier: _isSupplier,
        active: widget.existing?.active ?? true,
        notes: _notesCtrl.text.trim(),
      );
      if (widget.existing?.id != null) {
        await widget.datasource.updateContact(widget.existing!.id!, payload);
      } else {
        await widget.datasource.createContact(payload);
      }
      if (!mounted) return;
      widget.onDone(reload: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _archive() async {
    if (widget.existing?.id == null) return;
    setState(() => _saving = true);
    try {
      await widget.datasource.archiveContact(widget.existing!.id!);
      if (!mounted) return;
      widget.onDone(reload: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _unarchive() async {
    if (widget.existing?.id == null) return;
    setState(() => _saving = true);
    try {
      await widget.datasource.unarchiveContact(widget.existing!.id!);
      if (!mounted) return;
      widget.onDone(reload: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArchived = widget.existing != null && !widget.existing!.active;

    ImageProvider? previewProvider;
    if (_imageBytes != null) {
      previewProvider = MemoryImage(_imageBytes!);
    } else if (_imageDataUri != null &&
        _imageDataUri!.isNotEmpty &&
        !_imageDataUri!.startsWith('data:image')) {
      previewProvider = NetworkImage(_imageDataUri!);
    }

    return Column(
      children: [
        // Top Action Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => widget.onDone(reload: false),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Contacts'),
              ),
              const Text(' / ', style: TextStyle(color: AppTheme.textMuted)),
              Text(
                widget.existing == null ? 'New' : widget.existing!.name,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              if (isArchived) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Archived',
                    style: TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (widget.existing != null)
                TextButton.icon(
                  onPressed: _saving ? null : (isArchived ? _unarchive : _archive),
                  icon: Icon(
                    isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
                    size: 18,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: isArchived
                        ? AppTheme.primaryBlue
                        : const Color(0xFFDC2626),
                  ),
                  label: Text(isArchived ? 'Unarchive' : 'Archive'),
                ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => widget.onDone(reload: false),
                child: const Text('Discard'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: Text(_saving ? 'Saving...' : 'Save'),
              ),
            ],
          ),
        ),
        // Main Odoo-style Record Sheet
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row: Square Photo + Person/Company radio + Large Name + Email + Phone
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Square Photo Box (click to upload)
                            Column(
                              children: [
                                InkWell(
                                  onTap: _pickImage,
                                  child: Container(
                                    width: 118,
                                    height: 118,
                                    decoration: BoxDecoration(
                                      color: AppTheme.bgTint,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: AppTheme.borderLight),
                                      image: previewProvider != null
                                          ? DecorationImage(
                                              image: previewProvider,
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: previewProvider == null
                                        ? const Icon(
                                            Icons.add_a_photo_outlined,
                                            color: AppTheme.textMuted,
                                            size: 30,
                                          )
                                        : null,
                                  ),
                                ),
                                if (previewProvider != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextButton(
                                        onPressed: _pickImage,
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          minimumSize: const Size(0, 22),
                                        ),
                                        child: const Text('Change', style: TextStyle(fontSize: 11)),
                                      ),
                                      IconButton(
                                        tooltip: 'Remove Photo',
                                        onPressed: _removeImage,
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 14,
                                          color: Color(0xFFDC2626),
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(width: 22),
                            // Right side of header
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Person / Company radio toggles
                                  Row(
                                    children: [
                                      _typeRadio('PERSON', 'Person'),
                                      const SizedBox(width: 18),
                                      _typeRadio('COMPANY', 'Company'),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  // Large borderless Name input
                                  TextFormField(
                                    controller: _nameCtrl,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.textDark,
                                      height: 1.15,
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Name',
                                      hintStyle: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(color: AppTheme.primaryBlue),
                                      ),
                                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                                      isDense: true,
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                                  ),
                                  const SizedBox(height: 6),
                                  // Email with small icon
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.mail_rounded,
                                        size: 16,
                                        color: AppTheme.primaryBlue,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _inlineField(
                                          _emailCtrl,
                                          hint: 'Email',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  // Phone with icon + subtle underline + Call / SMS labels
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.phone_rounded,
                                        size: 16,
                                        color: AppTheme.primaryBlue,
                                      ),
                                      const SizedBox(width: 10),
                                      SizedBox(
                                        width: 240,
                                        child: TextFormField(
                                          controller: _phoneCtrl,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppTheme.textDark,
                                          ),
                                          decoration: const InputDecoration(
                                            hintText: 'Phone',
                                            hintStyle: TextStyle(color: Color(0xFF94A3B8)),
                                            isDense: true,
                                            contentPadding: EdgeInsets.only(bottom: 4),
                                            enabledBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(color: AppTheme.borderLight),
                                            ),
                                            focusedBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(color: AppTheme.primaryBlue),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      const Icon(Icons.call_outlined, size: 14, color: AppTheme.primaryBlue),
                                      const SizedBox(width: 3),
                                      const Text(
                                        'Call',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: AppTheme.primaryBlue,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.sms_outlined, size: 14, color: AppTheme.primaryBlue),
                                      const SizedBox(width: 3),
                                      const Text(
                                        'SMS',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: AppTheme.primaryBlue,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Two-column labeled grid (matches Odoo layout)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Column: Address
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _labeledRow(
                                    'Address',
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _inlineField(_streetCtrl, hint: 'Street...'),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: _inlineField(_cityCtrl, hint: 'City'),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              flex: 2,
                                              child: _inlineField(_regionCtrl, hint: 'Region'),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        _inlineField(_countryCtrl, hint: 'Country'),
                                      ],
                                    ),
                                    alignTop: true,
                                  ),
                                  const SizedBox(height: 12),
                                  _labeledRow(
                                    'Mobile',
                                    _inlineField(_mobileCtrl, hint: 'e.g. +251 9...'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 36),
                            // Right Column: Job Position, Tax ID (TIN), Website, Tags
                            Expanded(
                              child: Column(
                                children: [
                                  if (_contactType == 'PERSON') ...[
                                    _labeledRow(
                                      'Job Position',
                                      _inlineField(_jobCtrl, hint: 'e.g. Sales Representative'),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  _labeledRow(
                                    'Tax ID',
                                    _inlineField(_tinCtrl, hint: 'TIN Number'),
                                  ),
                                  const SizedBox(height: 10),
                                  _labeledRow(
                                    'Website',
                                    _inlineField(_websiteCtrl, hint: 'e.g. https://www.ethiorp.et'),
                                  ),
                                  const SizedBox(height: 10),
                                  _labeledRow(
                                    'Tags',
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        FilterChip(
                                          label: const Text('Customer', style: TextStyle(fontSize: 12)),
                                          selected: _isCustomer,
                                          onSelected: (v) => setState(() => _isCustomer = v),
                                          selectedColor: const Color(0xFF2563EB).withValues(alpha: 0.14),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        FilterChip(
                                          label: const Text('Supplier', style: TextStyle(fontSize: 12)),
                                          selected: _isSupplier,
                                          onSelected: (v) => setState(() => _isSupplier = v),
                                          selectedColor: const Color(0xFFD97706).withValues(alpha: 0.14),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // Bottom Notebook Tabs
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: AppTheme.borderLight),
                            ),
                          ),
                          child: Row(
                            children: List.generate(_subTabs.length, (i) {
                              final active = _activeSubTab == i;
                              return InkWell(
                                onTap: () => setState(() => _activeSubTab = i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: active ? Colors.white : Colors.transparent,
                                    border: active
                                        ? const Border(
                                            top: BorderSide(color: AppTheme.borderLight),
                                            left: BorderSide(color: AppTheme.borderLight),
                                            right: BorderSide(color: AppTheme.borderLight),
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    _subTabs[i],
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                                      color: active ? AppTheme.textDark : AppTheme.textMuted,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildSubTabContent(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _typeRadio(String value, String label) {
    final selected = _contactType == value;
    return InkWell(
      onTap: () => setState(() => _contactType = value),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppTheme.primaryBlue : const Color(0xFFCBD5E1),
                width: selected ? 5 : 1.5,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _labeledRow(String label, Widget field, {bool alignTop = false}) {
    return Row(
      crossAxisAlignment: alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 120,
          child: Padding(
            padding: EdgeInsets.only(top: alignTop ? 4 : 0),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: field),
      ],
    );
  }

  Widget _inlineField(TextEditingController ctrl, {required String hint}) {
    return TextFormField(
      controller: ctrl,
      style: const TextStyle(fontSize: 13.5, color: AppTheme.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppTheme.primaryBlue),
        ),
      ),
    );
  }

  Widget _buildSubTabContent() {
    switch (_activeSubTab) {
      case 0: // Contacts
        return Container(
          width: 280,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderLight),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'Add Contact',
            style: TextStyle(
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        );
      case 4: // Notes
        return TextFormField(
          controller: _notesCtrl,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Internal notes...',
            border: OutlineInputBorder(),
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            '${_subTabs[_activeSubTab]} settings will appear here.',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
          ),
        );
    }
  }
}
