import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../datasource/contacts_datasource.dart';
import '../models/contact_model.dart';
import '../utils/contact_image_helper.dart';
import '../widgets/create_child_contact_dialog.dart';
import '../widgets/odoo_pager.dart';
import '../../../shared/widgets/fullscreen_image_viewer.dart';

class ContactFormScreen extends StatefulWidget {
  final ContactModel? existing;
  final ContactsDatasource datasource;
  final void Function({bool reload, ContactModel? saved, int? removedId}) onDone;
  final int recordIndex;
  final int totalRecords;
  final VoidCallback? onPrevRecord;
  final VoidCallback? onNextRecord;

  const ContactFormScreen({
    super.key,
    this.existing,
    required this.datasource,
    required this.onDone,
    this.recordIndex = -1,
    this.totalRecords = 0,
    this.onPrevRecord,
    this.onNextRecord,
  });

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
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
  String? _busyAction; // 'save', 'archive', 'unarchive'
  bool get _saving => _busyAction != null;
  int _activeSubTab = 0;
  List<ContactModel> _children = [];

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
    _children = List<ContactModel>.from(c?.children ?? const []);
    if (c?.id != null && _contactType == 'COMPANY') {
      _loadChildren(c!.id!);
    }

    _imageDataUri = c?.imageUrl;
    _imageBytes = ContactImageHelper.decodeDataUriBytes(_imageDataUri);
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

  Future<void> _loadChildren(int parentId) async {
    try {
      final list = await widget.datasource.getChildren(parentId);
      if (!mounted) return;
      setState(() => _children = list);
    } catch (_) {}
  }

  Future<void> _openAddChildDialog() async {
    final parentId = widget.existing?.id;
    if (parentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please save this company first before adding contacts under it.'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CreateChildContactDialog(
        parentId: parentId,
        datasource: widget.datasource,
        onSaved: (created) => setState(() => _children.add(created)),
      ),
    );
  }

  Future<void> _pickImage() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;

    final file = files.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return;

    if (bytes.length > 2 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose an image smaller than 2 MB.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() {
      _imageBytes = bytes;
      _imageDataUri = ContactImageHelper.encodeToDataUri(bytes, file.extension);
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
    setState(() => _busyAction = 'save');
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
        country: _countryCtrl.text.trim().isEmpty
            ? 'Ethiopia'
            : _countryCtrl.text.trim(),
        isCustomer: _isCustomer,
        isSupplier: _isSupplier,
        active: widget.existing?.active ?? true,
        notes: _notesCtrl.text.trim(),
      );
      final ContactModel saved;
      if (widget.existing?.id != null) {
        saved = await widget.datasource.updateContact(widget.existing!.id!, payload);
      } else {
        saved = await widget.datasource.createContact(payload);
      }
      if (!mounted) return;
      AppToast.success(context, 'Contact saved successfully.');
      widget.onDone(saved: saved);
    } catch (e) {
      if (!mounted) return;
      AppToast.error(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _archive() async {
    if (widget.existing?.id == null) return;
    setState(() => _busyAction = 'archive');
    try {
      final id = widget.existing!.id!;
      await widget.datasource.archiveContact(id);
      if (!mounted) return;
      AppToast.info(context, 'Contact archived.');
      widget.onDone(removedId: id);
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _unarchive() async {
    if (widget.existing?.id == null) return;
    setState(() => _busyAction = 'unarchive');
    try {
      final id = widget.existing!.id!;
      await widget.datasource.unarchiveContact(id);
      if (!mounted) return;
      AppToast.info(context, 'Contact restored.');
      widget.onDone(removedId: id);
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _confirmDelete() async {
    final c = widget.existing;
    if (c?.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text(
          'Delete Contact Permanently?',
          style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently remove ${c!.name}. This action cannot be undone.',
          style: const TextStyle(color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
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
      final id = c!.id!;
      await widget.datasource.deleteContactPermanently(id);
      if (!mounted) return;
      AppToast.info(context, 'Contact deleted permanently.');
      widget.onDone(removedId: id);
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Delete failed: $e');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Widget _buildInventoryStyleAction({
    required String label,
    required String loadingLabel,
    required IconData icon,
    required bool isActive,
    required bool isAnyBusy,
    required VoidCallback onPressed,
    required Color activeBgColor,
    Color? idleColor,
  }) {
    final fg = idleColor ?? AppTheme.textDark;
    return Material(
      color: isActive ? activeBgColor : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: isAnyBusy ? null : onPressed,
        borderRadius: BorderRadius.circular(6),
        splashColor: Colors.black.withValues(alpha: 0.2),
        highlightColor: Colors.black.withValues(alpha: 0.14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                Icon(icon, color: isAnyBusy ? fg.withValues(alpha: 0.4) : fg, size: 18),
              const SizedBox(width: 6),
              Text(
                isActive ? loadingLabel : label,
                style: TextStyle(
                  color: isActive
                      ? AppTheme.textOnPrimary
                      : (isAnyBusy ? fg.withValues(alpha: 0.4) : fg),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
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
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              if (isArchived) ...[
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Archived',
                    style: TextStyle(
                      color: AppTheme.danger,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (widget.existing?.id != null) ...[
                _buildInventoryStyleAction(
                  label: isArchived ? 'Restore' : 'Archive',
                  loadingLabel: isArchived ? 'Restoring...' : 'Archiving...',
                  icon: isArchived
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                  isActive: _busyAction == 'archive' || _busyAction == 'unarchive',
                  isAnyBusy: _saving,
                  onPressed: isArchived ? _unarchive : _archive,
                  activeBgColor: const Color(0xFF92400E),
                  idleColor: const Color(0xFF92400E),
                ),
                const SizedBox(width: 4),
                _buildInventoryStyleAction(
                  label: 'Delete',
                  loadingLabel: 'Deleting...',
                  icon: Icons.delete_forever_outlined,
                  isActive: _busyAction == 'delete',
                  isAnyBusy: _saving,
                  onPressed: _confirmDelete,
                  activeBgColor: const Color(0xFF991B1B),
                  idleColor: AppTheme.danger,
                ),
                const SizedBox(width: 8),
              ],
              OutlinedButton(
                onPressed: _saving ? null : () => widget.onDone(reload: false),
                child: const Text('Discard'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _busyAction == 'save'
                      ? const Color(0xFF1E3A8A)
                      : AppTheme.primaryBlue,
                  disabledBackgroundColor: _busyAction == 'save'
                      ? const Color(0xFF1E3A8A)
                      : AppTheme.primaryBlue.withValues(alpha: 0.5),
                  foregroundColor: AppTheme.textOnPrimary,
                  disabledForegroundColor: AppTheme.textOnPrimary,
                ),
                child: _busyAction == 'save'
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.textOnPrimary,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text('Saving...'),
                        ],
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.save_outlined, size: 17),
                          SizedBox(width: 6),
                          Text('Save'),
                        ],
                      ),
              ),
              if (widget.recordIndex >= 0 && widget.totalRecords > 0) ...[
                const SizedBox(width: 14),
                OdooPager(
                  label: '${widget.recordIndex + 1} / ${widget.totalRecords}',
                  canPrev: widget.onPrevRecord != null,
                  canNext: widget.onNextRecord != null,
                  onPrev: widget.onPrevRecord,
                  onNext: widget.onNextRecord,
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                InkWell(
                                  onTap: previewProvider != null
                                      ? () => FullscreenImageViewer.open(
                                          context,
                                          imageProvider: previewProvider!,
                                          title: _nameCtrl.text.trim(),
                                        )
                                      : _pickImage,
                                  child: Container(
                                    width: 118,
                                    height: 118,
                                    decoration: BoxDecoration(
                                      color: AppTheme.bgTint,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: AppTheme.borderLight),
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
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4),
                                          minimumSize: const Size(0, 22),
                                        ),
                                        child: const Text('Change',
                                            style: TextStyle(fontSize: 15)),
                                      ),
                                      IconButton(
                                        tooltip: 'Remove Photo',
                                        onPressed: _removeImage,
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: AppTheme.danger,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(width: 22),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _typeRadio('PERSON', 'Person'),
                                      const SizedBox(width: 18),
                                      _typeRadio('COMPANY', 'Company'),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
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
                                        color: AppTheme.textSubtle,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                            color: AppTheme.primaryBlue),
                                      ),
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 4),
                                      isDense: true,
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Enter a name'
                                            : null,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.mail_rounded,
                                          size: 16,
                                          color: AppTheme.primaryBlue),
                                      const SizedBox(width: 10),
                                      Expanded(
                                          child: _inlineField(_emailCtrl,
                                              hint: 'Email')),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.phone_rounded,
                                          size: 16,
                                          color: AppTheme.primaryBlue),
                                      const SizedBox(width: 10),
                                      SizedBox(
                                        width: 240,
                                        child: TextFormField(
                                          controller: _phoneCtrl,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.textDark),
                                          decoration: const InputDecoration(
                                            hintText: 'Phone',
                                            hintStyle: TextStyle(
                                                color: AppTheme.textSubtle),
                                            isDense: true,
                                            contentPadding:
                                                EdgeInsets.only(bottom: 4),
                                            enabledBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: AppTheme.borderLight),
                                            ),
                                            focusedBorder: UnderlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: AppTheme.primaryBlue),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      const Icon(Icons.call_outlined,
                                          size: 14,
                                          color: AppTheme.primaryBlue),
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
                                      const Icon(Icons.sms_outlined,
                                          size: 14,
                                          color: AppTheme.primaryBlue),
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _labeledRow(
                                    'Address',
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _inlineField(_streetCtrl,
                                            hint: 'Street...'),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Expanded(
                                              flex: 2,
                                              child: _inlineField(_cityCtrl,
                                                  hint: 'City'),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              flex: 2,
                                              child: _inlineField(_regionCtrl,
                                                  hint: 'Region'),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        _inlineField(_countryCtrl,
                                            hint: 'Country'),
                                      ],
                                    ),
                                    alignTop: true,
                                  ),
                                  const SizedBox(height: 12),
                                  _labeledRow(
                                    'Mobile',
                                    _inlineField(_mobileCtrl,
                                        hint: 'e.g. +251 9...'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 36),
                            Expanded(
                              child: Column(
                                children: [
                                  if (_contactType == 'PERSON') ...[
                                    _labeledRow(
                                      'Job Position',
                                      _inlineField(_jobCtrl,
                                          hint: 'e.g. Sales Representative'),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  _labeledRow('Tax ID',
                                      _inlineField(_tinCtrl, hint: 'TIN Number')),
                                  const SizedBox(height: 10),
                                  _labeledRow(
                                    'Website',
                                    _inlineField(_websiteCtrl,
                                        hint: 'e.g. https://www.ethiorp.et'),
                                  ),
                                  const SizedBox(height: 10),
                                  _labeledRow(
                                    'Tags',
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        FilterChip(
                                          label: const Text('Customer',
                                              style: TextStyle(fontSize: 12)),
                                          selected: _isCustomer,
                                          onSelected: (v) =>
                                              setState(() => _isCustomer = v),
                                          selectedColor:
                                              AppTheme.accentBlue
                                                  .withValues(alpha: 0.14),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        FilterChip(
                                          label: const Text('Supplier',
                                              style: TextStyle(fontSize: 12)),
                                          selected: _isSupplier,
                                          onSelected: (v) =>
                                              setState(() => _isSupplier = v),
                                          selectedColor:
                                              AppTheme.warning
                                                  .withValues(alpha: 0.14),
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
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? Colors.white
                                        : AppTheme.transparent,
                                    border: active
                                        ? const Border(
                                            top: BorderSide(
                                                color: AppTheme.borderLight),
                                            left: BorderSide(
                                                color: AppTheme.borderLight),
                                            right: BorderSide(
                                                color: AppTheme.borderLight),
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    _subTabs[i],
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: active
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: active
                                          ? AppTheme.textDark
                                          : AppTheme.textMuted,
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
                color: selected
                    ? AppTheme.primaryBlue
                    : AppTheme.borderStrong,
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
      crossAxisAlignment:
          alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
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
        hintStyle: const TextStyle(fontSize: 13.5, color: AppTheme.textSubtle),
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
      case 0:
        if (_contactType != 'COMPANY') {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Switch contact type to Company to add contacts under it.',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13.5),
            ),
          );
        }
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ..._children.map((child) {
              final childImg =
                  ContactImageHelper.imageProviderFromValue(child.imageUrl);
              return Container(
                width: 280,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.borderLight),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                        image: childImg != null
                            ? DecorationImage(
                                image: childImg, fit: BoxFit.cover)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: childImg != null
                          ? null
                          : Text(
                              child.initials,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            child.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppTheme.textDark,
                            ),
                          ),
                          if (child.email != null &&
                              child.email!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.mail_rounded,
                                    size: 12, color: AppTheme.primaryBlue),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    child.email!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.textDark),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (child.phone != null &&
                              child.phone!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.phone_rounded,
                                    size: 12, color: AppTheme.primaryBlue),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    child.phone!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.textDark),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (child.jobTitle != null &&
                              child.jobTitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.work_rounded,
                                    size: 12, color: AppTheme.primaryBlue),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    child.jobTitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.textMuted),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            InkWell(
              onTap: _openAddChildDialog,
              borderRadius: BorderRadius.circular(4),
              child: Container(
                width: 280,
                height: 86,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.bgTint.withValues(alpha: 0.4),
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
              ),
            ),
          ],
        );
      case 4:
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
