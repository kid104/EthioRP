import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../datasource/contacts_datasource.dart';
import '../models/contact_model.dart';
import '../utils/contact_image_helper.dart';

class CreateChildContactDialog extends StatefulWidget {
  final int parentId;
  final ContactsDatasource datasource;
  final ValueChanged<ContactModel> onSaved;

  const CreateChildContactDialog({
    super.key,
    required this.parentId,
    required this.datasource,
    required this.onSaved,
  });

  @override
  State<CreateChildContactDialog> createState() =>
      _CreateChildContactDialogState();
}

class _CreateChildContactDialogState extends State<CreateChildContactDialog> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _roleType = 'Contact';
  String? _imageDataUri;
  Uint8List? _imageBytes;
  bool _saving = false;

  static const _roles = ['Contact', 'Invoice', 'Delivery', 'Other'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _jobCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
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

  Future<void> _save({required bool closeAfter}) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a name.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final notePrefix = _roleType == 'Contact' ? '' : '[$_roleType] ';
      final created = await widget.datasource.createChildContact(
        widget.parentId,
        ContactModel(
          name: name,
          contactType: 'PERSON',
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          jobTitle: _jobCtrl.text.trim(),
          imageUrl: _imageDataUri,
          notes: '$notePrefix${_notesCtrl.text.trim()}'.trim(),
        ),
      );
      widget.onSaved(created);
      if (!mounted) return;
      if (closeAfter) {
        Navigator.of(context).pop();
      } else {
        _nameCtrl.clear();
        _emailCtrl.clear();
        _phoneCtrl.clear();
        _jobCtrl.clear();
        _notesCtrl.clear();
        setState(() {
          _imageBytes = null;
          _imageDataUri = null;
          _roleType = 'Contact';
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: SizedBox(
        width: 680,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
              ),
              child: Row(
                children: [
                  const Text(
                    'Create Contact',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 18,
                    children: _roles.map((r) {
                      final selected = _roleType == r;
                      return InkWell(
                        onTap: () => setState(() => _roleType = r),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 15,
                              height: 15,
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
                              r,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: _pickImage,
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppTheme.bgTint,
                            border: Border.all(color: AppTheme.borderLight),
                            borderRadius: BorderRadius.circular(4),
                            image: _imageBytes != null
                                ? DecorationImage(
                                    image: MemoryImage(_imageBytes!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _imageBytes == null
                              ? const Icon(
                                  Icons.person_outline_rounded,
                                  size: 46,
                                  color: AppTheme.textMuted,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _nameCtrl,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w500),
                              decoration: const InputDecoration(
                                hintText: 'e.g. Abebe Kebede',
                                hintStyle: TextStyle(color: AppTheme.textSubtle),
                                isDense: true,
                                border: InputBorder.none,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _iconInput(Icons.mail_rounded, _emailCtrl, 'Email'),
                            const SizedBox(height: 6),
                            _iconInput(
                                Icons.phone_rounded, _phoneCtrl, 'Phone'),
                            const SizedBox(height: 6),
                            _iconInput(
                                Icons.work_rounded, _jobCtrl, 'Job title'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 60,
                        child: Text(
                          'Notes',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _notesCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Internal notes...',
                            hintStyle: TextStyle(
                                color: AppTheme.textSubtle, fontSize: 13),
                            isDense: true,
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppTheme.borderLight)),
              ),
              child: Row(
                children: [
                  ElevatedButton(
                    onPressed: _saving ? null : () => _save(closeAfter: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: AppTheme.textOnPrimary,
                    ),
                    child: const Text('Save & Close'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saving ? null : () => _save(closeAfter: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: AppTheme.textOnPrimary,
                    ),
                    child: const Text('Save & New'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Discard'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconInput(IconData icon, TextEditingController ctrl, String hint) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.primaryBlue),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: ctrl,
            style: const TextStyle(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(color: AppTheme.textSubtle, fontSize: 13.5),
              isDense: true,
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}
