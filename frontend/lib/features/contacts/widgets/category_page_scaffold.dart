import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';

class CategoryPageScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final int recordCount;
  final bool hasAnyContacts;
  final DataTable table;

  const CategoryPageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.searchController,
    required this.onSearchChanged,
    required this.recordCount,
    required this.hasAnyContacts,
    required this.table,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 300,
                height: 38,
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(
                        fontSize: 13.5, color: AppTheme.textMuted),
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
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
              const SizedBox(width: 16),
              Text(
                recordCount == 0 ? '0 / 0' : '1-$recordCount / $recordCount',
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: AppTheme.surface,
            width: double.infinity,
            height: double.infinity,
            child: !hasAnyContacts
                ? const Center(
                    child: Text(
                      'No registered contacts yet. Add a contact to see this breakdown.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(minWidth: constraints.maxWidth),
                            child: table,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
