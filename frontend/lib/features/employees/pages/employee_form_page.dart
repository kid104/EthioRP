import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../widgets/employee_kanban_card.dart';
import '../../../core/theme/app_theme.dart';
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
  bool _saving = false;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the required employee name.')),
      );
      return;
    }
    setState(() => _saving = true);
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
      if (mounted) Navigator.of(context).pop(saved);
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $err')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showAddSkillDialog() async {
    final empId = widget.initialEmployee?.id;
    if (empId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Save the employee first before adding skills.'),
        ),
      );
      return;
    }

    const otherOption = 'Other...';
    final typeCtrl = TextEditingController(text: 'Technical');
    final customNameCtrl = TextEditingController();
    final levelCtrl = TextEditingController(text: 'Intermediate');
    double progress = 60;

    // Seed immediately with the employee's local skills
    final skillSet = <String>{
      for (final s in _skills)
        if (s.skillName.trim().isNotEmpty) s.skillName.trim(),
    };
    List<String> availableSkills = skillSet.toList()..sort();
    String selectedSkill = availableSkills.isNotEmpty
        ? availableSkills.first
        : otherOption;

    bool loadingSkills = true;
    bool fetchStarted = false;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) {
          // Kick off the backend fetch once, right after the dialog opens
          if (!fetchStarted) {
            fetchStarted = true;
            widget.service
                .listSkillsInventory()
                .then((inventory) {
                  if (!ctx.mounted) return;
                  for (final s in inventory) {
                    if (s.skillName.trim().isNotEmpty) {
                      skillSet.add(s.skillName.trim());
                    }
                  }
                  final updated = skillSet.toList()..sort();
                  setDlg(() {
                    availableSkills = updated;
                    if (selectedSkill == otherOption &&
                        customNameCtrl.text.isEmpty &&
                        availableSkills.isNotEmpty) {
                      selectedSkill = availableSkills.first;
                    }
                    loadingSkills = false;
                  });
                })
                .catchError((_) {
                  if (!ctx.mounted) return;
                  setDlg(() => loadingSkills = false);
                });
          }

          final dropdownItems = [...availableSkills, otherOption];

          return AlertDialog(
            backgroundColor: AppTheme.surface,
            title: Text(
              'Add Skill',
              style: TextStyle(
                color: AppTheme.textDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: typeCtrl,
                    decoration: const InputDecoration(labelText: 'Skill Type'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: dropdownItems.contains(selectedSkill)
                        ? selectedSkill
                        : otherOption,
                    decoration: InputDecoration(
                      labelText: 'Skill Name',
                      suffixIcon: loadingSkills
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                    items: dropdownItems
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedSkill = v);
                    },
                  ),
                  if (selectedSkill == otherOption) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: customNameCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'New Skill Name',
                        hintText: 'e.g. Flutter, Amharic, Leadership',
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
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
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );

    final finalSkillName = selectedSkill == otherOption
        ? customNameCtrl.text.trim()
        : selectedSkill;

    if (added == true && finalSkillName.isNotEmpty) {
      final created = await widget.service.addSkill(
        empId,
        EmployeeSkillModel(
          employeeId: empId,
          employeeName: _nameCtrl.text.trim(),
          skillType: typeCtrl.text.trim(),
          skillName: finalSkillName,
          levelName: levelCtrl.text.trim(),
          levelProgress: progress.round(),
        ),
      );
      if (mounted) setState(() => _skills.add(created));
    }
  }

  Future<void> _toggleArchive() async {
    final emp = widget.initialEmployee;
    if (emp?.id == null) return;
    final willArchive = emp!.active;
    setState(() => _saving = true);
    try {
      if (willArchive) {
        await widget.service.archiveEmployee(emp.id!);
      } else {
        await widget.service.restoreEmployee(emp.id!);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(willArchive ? 'Employee archived.' : 'Employee restored.'),
        ),
      );
      Navigator.of(context).pop(emp);
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status update failed: $err')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
    setState(() => _saving = true);
    try {
      await widget.service.deleteEmployeePermanently(emp!.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employee deleted permanently.')),
      );
      Navigator.of(context).pop(emp);
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $err')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
            TextButton.icon(
              onPressed: _saving ? null : _toggleArchive,
              icon: Icon(
                widget.initialEmployee!.active
                    ? Icons.archive_outlined
                    : Icons.unarchive_outlined,
                color: AppTheme.textOnPrimary,
                size: 18,
              ),
              label: Text(
                widget.initialEmployee!.active ? 'Archive' : 'Restore',
                style: TextStyle(
                  color: AppTheme.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _saving ? null : _confirmAndDelete,
              icon: Icon(
                Icons.delete_forever_outlined,
                color: AppTheme.textOnPrimary,
                size: 18,
              ),
              label: Text(
                'Delete',
                style: TextStyle(
                  color: AppTheme.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: Icon(Icons.save_outlined, color: AppTheme.textOnPrimary, size: 18),
            label: Text('Save', style: TextStyle(color: AppTheme.textOnPrimary, fontWeight: FontWeight.w700)),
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
