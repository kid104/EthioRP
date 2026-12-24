import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/employee_model.dart';

class SkillsInventoryPage extends StatefulWidget {
  final List<EmployeeSkillModel> skills;
  final bool loading;

  const SkillsInventoryPage({
    super.key,
    required this.skills,
    this.loading = false,
  });

  @override
  State<SkillsInventoryPage> createState() => _SkillsInventoryPageState();
}

class _SkillsInventoryPageState extends State<SkillsInventoryPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  // Both start empty so everything is collapsed by default
  final Set<String> _expandedTypes = {};
  final Set<String> _expandedSkills = {};
  final Set<int> _selectedIds = {};

  // Default general skill categories (new custom types are added automatically)
  static const List<String> _defaultCategories = [
    'Languages',
    'Soft Skills',
    'Programming Languages',
    'Marketing',
  ];

  // Keywords used to route skills when skillType is empty or overly broad ("Skills")
  static const Map<String, List<String>> _categoryKeywords = {
    'Languages': [
      'english',
      'french',
      'spanish',
      'german',
      'amharic',
      'oromo',
      'arabic',
      'chinese',
      'mandarin',
      'japanese',
      'italian',
      'portuguese',
      'russian',
      'language',
      'translation',
      'writing',
    ],
    'Programming Languages': [
      'dart',
      'flutter',
      'java',
      'spring',
      'python',
      'javascript',
      'typescript',
      'react',
      'angular',
      'vue',
      'node',
      'sql',
      'mysql',
      'postgres',
      'tidb',
      'c++',
      'c#',
      'go',
      'rust',
      'php',
      'ruby',
      'kotlin',
      'swift',
      'html',
      'css',
      'git',
      'docker',
      'api',
      'backend',
      'frontend',
    ],
    'Soft Skills': [
      'teamwork',
      'communication',
      'leadership',
      'problem',
      'decision',
      'time management',
      'negotiation',
      'presentation',
      'creativity',
      'adaptability',
      'collaboration',
      'conflict',
      'mentoring',
    ],
    'Marketing': [
      'marketing',
      'seo',
      'sem',
      'social media',
      'branding',
      'advertising',
      'campaign',
      'copywriting',
      'analytics',
      'sales',
      'email marketing',
    ],
  };

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<EmployeeSkillModel> get _filteredSkills {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.skills;
    return widget.skills.where((s) {
      return s.employeeName.toLowerCase().contains(q) ||
          s.skillType.toLowerCase().contains(q) ||
          s.skillName.toLowerCase().contains(q) ||
          s.levelName.toLowerCase().contains(q);
    }).toList();
  }

  /// Resolves a skill's group name, never creating a broad "Skills" group.
  String _resolveTypeName(String rawType, String skillName) {
    final trimmedType = rawType.trim();
    final lowerType = trimmedType.toLowerCase();
    final lowerSkill = skillName.trim().toLowerCase();

    // If a specific non-broad type is already given, match default casing or keep it
    if (trimmedType.isNotEmpty &&
        lowerType != 'skills' &&
        lowerType != 'skill' &&
        lowerType != 'general') {
      for (final cat in _defaultCategories) {
        if (cat.toLowerCase() == lowerType) return cat;
      }
      return trimmedType;
    }

    // Otherwise infer the appropriate group from the skill name
    for (final entry in _categoryKeywords.entries) {
      for (final kw in entry.value) {
        if (lowerSkill.contains(kw)) {
          return entry.key;
        }
      }
    }

    // Fallback when neither type nor skill matches a known category
    return 'Other';
  }

  /// Builds: SkillType -> SkillName -> List<EmployeeSkillModel>
  Map<String, Map<String, List<EmployeeSkillModel>>> _buildGroups(
    List<EmployeeSkillModel> items,
  ) {
    final Map<String, Map<String, List<EmployeeSkillModel>>> grouped = {};

    // Always show the general categories when not searching
    if (_query.trim().isEmpty) {
      for (final cat in _defaultCategories) {
        grouped[cat] = {};
      }
    }

    for (final s in items) {
      final skillName = s.skillName.trim().isEmpty
          ? 'Unspecified'
          : s.skillName.trim();
      final type = _resolveTypeName(s.skillType, skillName);

      grouped.putIfAbsent(type, () => {});
      grouped[type]!.putIfAbsent(skillName, () => []);
      grouped[type]![skillName]!.add(s);
    }

    // Ensure a broad "Skills" group never appears
    grouped.removeWhere(
      (k, _) => k.toLowerCase() == 'skills' || k.toLowerCase() == 'skill',
    );

    return grouped;
  }

  String _formatPercent(List<EmployeeSkillModel> items) {
    if (items.isEmpty) return '0%';
    final avg =
        items.fold<int>(0, (sum, e) => sum + e.levelProgress) / items.length;
    if (avg == avg.roundToDouble()) return '${avg.toInt()}%';
    return '${avg.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}%';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'E';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _filteredSkills;
    final grouped = _buildGroups(filtered);
    final typeKeys = grouped.keys.toList();

    return Column(
      children: [
        // Top toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              Text(
                'Skills Inventory',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _query = v),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textDark,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search skills or types...',
                              hintStyle: TextStyle(
                                color: AppTheme.textSubtle,
                                fontSize: 13,
                              ),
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
                typeKeys.isEmpty
                    ? '0 / 0'
                    : '1-${typeKeys.length} / ${typeKeys.length}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Column header row
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceMuted,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              const SizedBox(width: 34),
              Expanded(flex: 3, child: Text('Employee', style: _headerStyle())),
              Expanded(
                flex: 2,
                child: Text('Skill Type', style: _headerStyle()),
              ),
              Expanded(flex: 2, child: Text('Skill', style: _headerStyle())),
              Expanded(
                flex: 2,
                child: Text('Skill Level', style: _headerStyle()),
              ),
              SizedBox(
                width: 120,
                child: Text(
                  'Level Progress',
                  textAlign: TextAlign.right,
                  style: _headerStyle(),
                ),
              ),
            ],
          ),
        ),

        // Scrollable grouped rows
        Expanded(
          child: grouped.isEmpty
              ? Center(
                  child: Text(
                    'No skills match your search.',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                  ),
                )
              : Container(
                  color: AppTheme.surface,
                  child: ListView(children: _buildGroupedRows(grouped)),
                ),
        ),
      ],
    );
  }

  TextStyle _headerStyle() => TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: AppTheme.textDark,
  );

  List<Widget> _buildGroupedRows(
    Map<String, Map<String, List<EmployeeSkillModel>>> grouped,
  ) {
    final rows = <Widget>[];

    for (final typeEntry in grouped.entries) {
      final typeName = typeEntry.key;
      final skillMap = typeEntry.value;
      final allTypeItems = skillMap.values.expand((e) => e).toList();
      final isTypeExpanded = _expandedTypes.contains(typeName);

      // Level 1: General Skill Type Group (collapsed by default)
      rows.add(
        InkWell(
          onTap: () {
            setState(() {
              if (isTypeExpanded) {
                _expandedTypes.remove(typeName);
              } else {
                _expandedTypes.add(typeName);
              }
            });
          },
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
            ),
            child: Row(
              children: [
                Icon(
                  isTypeExpanded
                      ? Icons.arrow_drop_down_rounded
                      : Icons.arrow_right_rounded,
                  size: 22,
                  color: AppTheme.textDark,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '$typeName (${allTypeItems.length})',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    _formatPercent(allTypeItems),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (!isTypeExpanded) continue;

      if (skillMap.isEmpty) {
        rows.add(
          Container(
            height: 38,
            padding: const EdgeInsets.only(left: 48, right: 14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              'No skills added under $typeName yet.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSubtle,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        );
        continue;
      }

      // Level 2: Sub-skill groups (also collapsed by default — employees hidden)
      for (final skillEntry in skillMap.entries) {
        final skillName = skillEntry.key;
        final items = skillEntry.value;
        final subKey = '$typeName::$skillName';
        final isSkillExpanded = _expandedSkills.contains(subKey);

        rows.add(
          InkWell(
            onTap: () {
              setState(() {
                if (isSkillExpanded) {
                  _expandedSkills.remove(subKey);
                } else {
                  _expandedSkills.add(subKey);
                }
              });
            },
            child: Container(
              height: 38,
              padding: const EdgeInsets.only(left: 34, right: 14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
              ),
              child: Row(
                children: [
                  Icon(
                    isSkillExpanded
                        ? Icons.arrow_drop_down_rounded
                        : Icons.arrow_right_rounded,
                    size: 20,
                    color: AppTheme.textDark,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '$skillName (${items.length})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: Text(
                      _formatPercent(items),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        // Only show employees when the sub-skill itself is expanded
        if (!isSkillExpanded) continue;

        for (final s in items) {
          rows.add(_buildEmployeeRow(s, resolvedType: typeName));
        }
      }
    }

    return rows;
  }

  Widget _buildEmployeeRow(
    EmployeeSkillModel s, {
    required String resolvedType,
  }) {
    final rowKey = s.id ?? s.hashCode;
    final checked = _selectedIds.contains(rowKey);

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: checked ? AppTheme.primaryBlueLight : AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Checkbox(
              value: checked,
              activeColor: AppTheme.primaryBlue,
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _selectedIds.add(rowKey);
                  } else {
                    _selectedIds.remove(rowKey);
                  }
                });
              },
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.14),
                  child: Text(
                    _initials(s.employeeName),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.employeeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              resolvedType,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              s.skillName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              s.levelName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
          ),
          SizedBox(
            width: 120,
            child: Text(
              '${s.levelProgress}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
