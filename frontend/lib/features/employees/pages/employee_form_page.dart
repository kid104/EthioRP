import '../../../core/state/app_stores.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../widgets/employee_kanban_card.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';
import '../models/employee_model.dart';
import '../service/employees_service.dart';

class EmployeeFormPage extends StatefulWidget {
  final EmployeeModel? initialEmployee;
  final List<DepartmentModel> departments;
  final EmployeesService service;

  const EmployeeFormPage({
    super.key,
    this.initialEmployee,
    required this.departments,
    required this.service,
  });

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _jobCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _tagsCtrl;
  late final TextEditingController _startDateCtrl;
  late final TextEditingController _endDateCtrl;
  late final TextEditingController _privateEmailCtrl;
  late final TextEditingController _privatePhoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _emergencyContactCtrl;
  late final TextEditingController _emergencyPhoneCtrl;

  int? _departmentId;
  String? _avatarUrl;
  String? _busyAction; // 'save', 'archive', 'delete'
  bool get _saving => _busyAction != null;
  late List<EmployeeSkillModel> _skills;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEmployee;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _jobCtrl = TextEditingController(text: e?.jobTitle ?? '');
    _emailCtrl = TextEditingController(text: e?.workEmail ?? '');
    _phoneCtrl = TextEditingController(text: e?.workPhone ?? '');
    _companyCtrl = TextEditingController(text: e?.companyName ?? 'EthioRP');
    _locationCtrl = TextEditingController(text: e?.workLocation ?? '');
    _tagsCtrl = TextEditingController(text: (e?.tags ?? []).join(', '));
    _startDateCtrl = TextEditingController(text: e?.contractStartDate ?? '');
    _endDateCtrl = TextEditingController(text: e?.contractEndDate ?? '');
    _privateEmailCtrl = TextEditingController(text: e?.privateEmail ?? '');
    _privatePhoneCtrl = TextEditingController(text: e?.privatePhone ?? '');
    _addressCtrl = TextEditingController(text: e?.homeAddress ?? '');
    _emergencyContactCtrl = TextEditingController(text: e?.emergencyContact ?? '');
    _emergencyPhoneCtrl = TextEditingController(text: e?.emergencyPhone ?? '');
    _departmentId = e?.departmentId;
    _avatarUrl = e?.avatarUrl;
    _skills = List.of(e?.skills ?? []);
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _jobCtrl, _emailCtrl, _phoneCtrl, _companyCtrl,
      _locationCtrl, _tagsCtrl, _startDateCtrl, _endDateCtrl,
      _privateEmailCtrl, _privatePhoneCtrl, _addressCtrl,
      _emergencyContactCtrl, _emergencyPhoneCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    final ext = (file.extension ?? 'png').toLowerCase();
    final mime = ext == 'jpg' ? 'jpeg' : ext;
    final encoded = base64Encode(bytes);
    setState(() => _avatarUrl = 'data:image/$mime;base64,$encoded');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      AppToast.error(context, 'Please enter the required employee name.');
      return;
    }
    setState(() => _busyAction = 'save');
    try {
      final tags = _tagsCtrl.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      final payload = EmployeeModel(
        id: widget.initialEmployee?.id,
        name: _nameCtrl.text.trim(),
        jobTitle: _jobCtrl.text.trim().isEmpty ? null : _jobCtrl.text.trim(),
        workEmail: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        workPhone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        companyName: _companyCtrl.text.trim().isEmpty ? 'EthioRP' : _companyCtrl.text.trim(),
        workLocation: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
        departmentId: _departmentId,
        contractStartDate: _startDateCtrl.text.trim().isEmpty ? null : _startDateCtrl.text.trim(),
        contractEndDate: _endDateCtrl.text.trim().isEmpty ? null : _endDateCtrl.text.trim(),
        privateEmail: _privateEmailCtrl.text.trim().isEmpty ? null : _privateEmailCtrl.text.trim(),
        privatePhone: _privatePhoneCtrl.text.trim().isEmpty ? null : _privatePhoneCtrl.text.trim(),
        homeAddress: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
        emergencyContact: _emergencyContactCtrl.text.trim().isEmpty ? null : _emergencyContactCtrl.text.trim(),
        emergencyPhone: _emergencyPhoneCtrl.text.trim().isEmpty ? null : _emergencyPhoneCtrl.text.trim(),
        tags: tags,
        avatarUrl: _avatarUrl,
        avatarColor: widget.initialEmployee?.avatarColor ?? '#1D4ED8',
      );

      final saved = await widget.service.saveEmployee(payload);
      if (mounted) {
        AppToast.success(context, 'Employee saved successfully.');
        Navigator.of(context).pop({'saved': saved});
      }
    } catch (err) {
      if (mounted) {
        AppToast.error(context, 'Save failed: $err');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _showAddSkillDialog() async {
    final empId = widget.initialEmployee?.id;
    if (empId == null) {
      AppToast.info(context, 'Save the employee first before adding skills.');
      return;
    }

    const otherOption = 'Other';
    final Map<String, Set<String>> skillsByType = {};

    void mergeCatalog(Iterable<EmployeeSkillModel> items) {
      for (final s in items) {
        final t = s.skillType.trim();
        final n = s.skillName.trim();
        if (t.isEmpty) continue;
        final bucket = skillsByType.putIfAbsent(t, () => <String>{});
        if (n.isNotEmpty) bucket.add(n);
      }
    }

    // Seed immediately from skills already loaded on this employee
    mergeCatalog(_skills);
    var registeredTypes = skillsByType.keys.toList()..sort();

    String selectedType = registeredTypes.isNotEmpty
        ? registeredTypes.first
        : otherOption;
    List<String> skillsForSelectedType() {
      if (selectedType == otherOption) return const [];
      final list = skillsByType[selectedType]?.toList() ?? <String>[];
      list.sort();
      return list;
    }

    var availableSkills = skillsForSelectedType();
    String selectedSkill = availableSkills.isNotEmpty
        ? availableSkills.first
        : otherOption;

    final customTypeCtrl = TextEditingController();
    final customNameCtrl = TextEditingController();
    final levelCtrl = TextEditingController(text: 'Intermediate');
    double progress = 60;
    bool loadingCatalog = true;
    bool fetchStarted = false;
    bool dialogOpen = true;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          // Kick off background fetch once the dialog is already visible
          if (!fetchStarted) {
            fetchStarted = true;
            widget.service
                .listSkillsInventory()
                .then((catalog) {
                  if (!dialogOpen || !ctx.mounted) return;
                  setDlg(() {
                    final prevType = selectedType;
                    final prevSkill = selectedSkill;
                    mergeCatalog(catalog);
                    registeredTypes = skillsByType.keys.toList()..sort();

                    // Preserve user's choice if they already changed it
                    if (prevType == otherOption &&
                        customTypeCtrl.text.trim().isNotEmpty) {
                      selectedType = otherOption;
                    } else if (registeredTypes.contains(prevType)) {
                      selectedType = prevType;
                    } else if (registeredTypes.isNotEmpty) {
                      selectedType = registeredTypes.first;
                    } else {
                      selectedType = otherOption;
                    }

                    availableSkills = skillsForSelectedType();
                    if (prevSkill == otherOption &&
                        customNameCtrl.text.trim().isNotEmpty) {
                      selectedSkill = otherOption;
                    } else if (availableSkills.contains(prevSkill)) {
                      selectedSkill = prevSkill;
                    } else if (availableSkills.isNotEmpty) {
                      selectedSkill = availableSkills.first;
                    } else {
                      selectedSkill = otherOption;
                    }
                    loadingCatalog = false;
                  });
                })
                .catchError((_) {
                  if (!dialogOpen || !ctx.mounted) return;
                  setDlg(() => loadingCatalog = false);
                });
          }

          return AlertDialog(
            title: Row(
              children: [
                const Text('Add Skill'),
                if (loadingCatalog) ...[
                  const SizedBox(width: 10),
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'type_dd_${registeredTypes.length}_$selectedType',
                      ),
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Skill Type',
                      ),
                      items: [
                        ...registeredTypes.map(
                          (t) => DropdownMenuItem<String>(
                            value: t,
                            child: Text(t),
                          ),
                        ),
                        const DropdownMenuItem<String>(
                          value: otherOption,
                          child: Text('Other (Add new type)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val == null) return;
                        setDlg(() {
                          selectedType = val;
                          availableSkills = skillsForSelectedType();
                          selectedSkill = availableSkills.isNotEmpty
                              ? availableSkills.first
                              : otherOption;
                        });
                      },
                    ),
                    if (selectedType == otherOption) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: customTypeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'New Skill Type',
                          hintText: 'e.g. Technical, Language, Management',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'skill_dd_${selectedType}_${availableSkills.length}_$selectedSkill',
                      ),
                      value: selectedSkill,
                      decoration: const InputDecoration(
                        labelText: 'Skill Name',
                      ),
                      items: [
                        ...availableSkills.map(
                          (n) => DropdownMenuItem<String>(
                            value: n,
                            child: Text(n),
                          ),
                        ),
                        const DropdownMenuItem<String>(
                          value: otherOption,
                          child: Text('Other (Add new skill)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val == null) return;
                        setDlg(() => selectedSkill = val);
                      },
                    ),
                    if (selectedSkill == otherOption) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: customNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'New Skill Name',
                          hintText: 'e.g. Flutter, Accounting, Amharic',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: levelCtrl,
                      decoration: const InputDecoration(labelText: 'Level'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Proficiency: ${progress.round()}%'),
                        Expanded(
                          child: Slider(
                            value: progress,
                            min: 0,
                            max: 100,
                            divisions: 20,
                            onChanged: (v) => setDlg(() => progress = v),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final typeVal = selectedType == otherOption
                      ? customTypeCtrl.text.trim()
                      : selectedType;
                  final nameVal = selectedSkill == otherOption
                      ? customNameCtrl.text.trim()
                      : selectedSkill;
                  if (typeVal.isEmpty || nameVal.isEmpty) {
                    AppToast.info(
                      ctx,
                      'Please enter both skill type and skill name.',
                    );
                    return;
                  }
                  Navigator.pop(ctx, true);
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
    dialogOpen = false;

    final finalType = selectedType == otherOption
        ? customTypeCtrl.text.trim()
        : selectedType;
    final finalName = selectedSkill == otherOption
        ? customNameCtrl.text.trim()
        : selectedSkill;

    customTypeCtrl.dispose();
    customNameCtrl.dispose();

    if (added == true && finalType.isNotEmpty && finalName.isNotEmpty) {
      final created = await widget.service.addSkill(
        empId,
        EmployeeSkillModel(
          employeeId: empId,
          employeeName: _nameCtrl.text.trim(),
          skillType: finalType,
          skillName: finalName,
          levelName: levelCtrl.text.trim(),
          levelProgress: progress.round(),
        ),
      );
      if (mounted) {
        setState(() => _skills.add(created));
        AppStores.markDirty(const [DataTopic.employeesSkills]);
        AppToast.success(context, 'Added "$finalName" ($finalType).');
      }
    }
    levelCtrl.dispose();
  }

  Future<void> _toggleArchive() async {
    final emp = widget.initialEmployee;
    if (emp?.id == null) return;
    final willArchive = emp!.active;
    setState(() => _busyAction = 'archive');
    try {
      if (willArchive) {
        await widget.service.archiveEmployee(emp.id!);
      } else {
        await widget.service.restoreEmployee(emp.id!);
      }
      if (!mounted) return;
      AppToast.info(context, willArchive ? 'Employee archived.' : 'Employee restored.');
      Navigator.of(context).pop({'removedId': emp.id});
    } catch (err) {
      if (mounted) {
        AppToast.error(context, 'Status update failed: $err');
      }
    } finally {
      if (mounted) setState(() => _busyAction = null);
    }
  }

  Future<void> _confirmAndDelete() async {
    final emp = widget.initialEmployee;
    if (emp?.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(
          'Delete Employee Permanently?',
          style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently remove ${emp!.name} and their data. This action cannot be undone.',
          style: TextStyle(color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: AppTheme.textOnPrimary,
            ),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _busyAction = 'delete');
    try {
      await widget.service.deleteEmployeePermanently(emp!.id!);
      if (!mounted) return;
      AppToast.info(context, 'Employee deleted permanently.');
      Navigator.of(context).pop({'removedId': emp.id});
    } catch (err) {
      if (mounted) {
        AppToast.error(context, 'Delete failed: $err');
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
    final isEdit = widget.initialEmployee != null;
    return Scaffold(
      backgroundColor: AppTheme.bgTint,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.textOnPrimary,
        title: Text(isEdit ? widget.initialEmployee!.name : 'New Employee'),
        actions: [
          if (isEdit && widget.initialEmployee?.id != null) ...[
            _buildAppBarAction(
              label: widget.initialEmployee!.active ? 'Archive' : 'Restore',
              loadingLabel: widget.initialEmployee!.active ? 'Archiving...' : 'Restoring...',
              icon: widget.initialEmployee!.active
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
              onPressed: _confirmAndDelete,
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
      body: DefaultTabController(
        length: 3,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                color: AppTheme.surface,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Column(
                          children: [
                            EmployeeAvatar(
                              name: _nameCtrl.text.isEmpty ? 'E' : _nameCtrl.text,
                              avatarUrl: _avatarUrl,
                              avatarColorHex: widget.initialEmployee?.avatarColor ?? '#1D4ED8',
                              width: 68,
                              height: 68,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(onPressed: _pickPhoto, child: const Text('Upload')),
                                if ((_avatarUrl ?? '').isNotEmpty)
                                  TextButton(
                                    onPressed: () => setState(() => _avatarUrl = null),
                                    child: const Text('Remove'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Employee Name *', border: OutlineInputBorder()),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _jobCtrl,
                            decoration: const InputDecoration(labelText: 'Job Title', border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const TabBar(
                      labelColor: AppTheme.primaryBlue,
                      indicatorColor: AppTheme.primaryBlue,
                      tabs: [
                        Tab(text: 'Work Information'),
                        Tab(text: 'Private Information'),
                        Tab(text: 'Skills'),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildWorkTab(),
                    _buildPrivateTab(),
                    _buildSkillsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 340,
              child: DropdownButtonFormField<int?>(
                value: _departmentId,
                decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('None')),
                  ...widget.departments.map((d) => DropdownMenuItem<int?>(value: d.id, child: Text(d.name))),
                ],
                onChanged: (v) => setState(() => _departmentId = v),
              ),
            ),
            SizedBox(width: 340, child: TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Work Email', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Work Phone', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _companyCtrl, decoration: const InputDecoration(labelText: 'Company', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Work Location', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _tagsCtrl, decoration: const InputDecoration(labelText: 'Tags (comma separated)', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _startDateCtrl, decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _endDateCtrl, decoration: const InputDecoration(labelText: 'End Date (YYYY-MM-DD)', border: OutlineInputBorder()))),
          ],
        ),
      ],
    );
  }

  Widget _buildPrivateTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(width: 340, child: TextFormField(controller: _privateEmailCtrl, decoration: const InputDecoration(labelText: 'Private Email', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _privatePhoneCtrl, decoration: const InputDecoration(labelText: 'Private Phone', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Home Address', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _emergencyContactCtrl, decoration: const InputDecoration(labelText: 'Emergency Contact', border: OutlineInputBorder()))),
            SizedBox(width: 340, child: TextFormField(controller: _emergencyPhoneCtrl, decoration: const InputDecoration(labelText: 'Emergency Phone', border: OutlineInputBorder()))),
          ],
        ),
      ],
    );
  }

  Widget _buildSkillsTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElevatedButton.icon(
            onPressed: _showAddSkillDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Skill'),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _skills.isEmpty
                ? const Center(child: Text('No skills recorded yet.'))
                : ListView.separated(
                    itemCount: _skills.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final s = _skills[i];
                      return ListTile(
                        title: Text('${s.skillName} (${s.skillType})'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.levelName} • ${s.levelProgress}%'),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(value: s.levelProgress / 100),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                          onPressed: s.id == null
                              ? null
                              : () async {
                                  await widget.service.deleteSkill(s.id!);
                                  AppStores.markDirty(const [DataTopic.employeesSkills]);
                                  if (mounted) setState(() => _skills.removeAt(i));
                                },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
