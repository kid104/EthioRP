import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/fullscreen_image_viewer.dart';
import '../models/employee_model.dart';

class EmployeeAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final String avatarColorHex;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final double fontSize;

  const EmployeeAvatar({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.avatarColorHex,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.fontSize = 26,
  });

  Color _parseColor(String hex) {
    final clean = hex.replaceAll('#', '');
    final val = int.tryParse(clean, radix: 16);
    if (val == null) return AppTheme.primaryBlue;
    return Color(clean.length == 6 ? 0xFF000000 | val : val);
  }

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'E';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: _parseColor(avatarColorHex).withValues(alpha: 0.9),
      alignment: Alignment.center,
      child: Text(
        _initials(name),
        style: TextStyle(
          color: AppTheme.surface,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl?.trim() ?? '';
    Widget content = _fallback();
    ImageProvider? previewProvider;

    if (url.startsWith('data:image')) {
      final commaIndex = url.indexOf(',');
      if (commaIndex != -1) {
        try {
          final bytes = base64Decode(url.substring(commaIndex + 1));
          previewProvider = MemoryImage(bytes);
          content = Image.memory(
            bytes,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallback(),
          );
        } catch (_) {
          content = _fallback();
        }
      }
    } else if (url.startsWith('http')) {
      previewProvider = NetworkImage(url);
      content = Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    final clipped = ClipRRect(borderRadius: borderRadius, child: content);
    if (previewProvider == null) return clipped;

    return GestureDetector(
      onTap: () => FullscreenImageViewer.open(
        context,
        imageProvider: previewProvider!,
        title: name,
      ),
      child: clipped,
    );
  }
}

class EmployeeKanbanCard extends StatelessWidget {
  final EmployeeModel employee;
  final VoidCallback onTap;

  const EmployeeKanbanCard({
    super.key,
    required this.employee,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateText = [
      if (employee.contractStartDate != null && employee.contractStartDate!.isNotEmpty)
        employee.contractStartDate!,
      if (employee.contractEndDate != null && employee.contractEndDate!.isNotEmpty)
        employee.contractEndDate!,
    ].join(' - ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmployeeAvatar(
              name: employee.name,
              avatarUrl: employee.avatarUrl,
              avatarColorHex: employee.avatarColor,
              width: 130,
              height: double.infinity,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(9)),
              fontSize: 28,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      employee.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if ((employee.jobTitle ?? '').isNotEmpty)
                      _infoRow(Icons.work_outline_rounded, employee.jobTitle!),
                    if ((employee.workEmail ?? '').isNotEmpty)
                      _infoRow(Icons.mail_outline_rounded, employee.workEmail!),
                    if ((employee.workPhone ?? '').isNotEmpty)
                      _infoRow(Icons.phone_outlined, employee.workPhone!),
                    if (dateText.isNotEmpty)
                      _infoRow(Icons.calendar_today_outlined, dateText),
                    if (employee.tags.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: employee.tags.map((t) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlueLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              t,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppTheme.primaryBlue.withValues(alpha: 0.75)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
