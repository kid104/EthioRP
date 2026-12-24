import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme.dart';

enum CategorySection {
  contactTags,
  industries,
  countries,
  fedStates,
  countryGroups,
}

Future<CategorySection?> showContactsCategoriesMenu(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  return showMenu<CategorySection>(
    context: context,
    color: AppTheme.surface,
    elevation: 6,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
      side: const BorderSide(color: AppTheme.borderLight),
    ),
    position: RelativeRect.fromLTRB(290, 50, width - 290, 0),
    items: const [
      PopupMenuItem(
        value: CategorySection.contactTags,
        height: 36,
        child: Text('Contact Tags', style: TextStyle(fontSize: 13.5)),
      ),
      PopupMenuItem(
        value: CategorySection.industries,
        height: 36,
        child: Text('Industries', style: TextStyle(fontSize: 13.5)),
      ),
      PopupMenuItem(
        enabled: false,
        height: 28,
        child: Text(
          'Localization',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.textMuted,
          ),
        ),
      ),
      PopupMenuItem(
        value: CategorySection.countries,
        height: 34,
        child: Padding(
          padding: EdgeInsets.only(left: 10),
          child: Text('Countries', style: TextStyle(fontSize: 13.5)),
        ),
      ),
      PopupMenuItem(
        value: CategorySection.fedStates,
        height: 34,
        child: Padding(
          padding: EdgeInsets.only(left: 10),
          child: Text('Fed. States', style: TextStyle(fontSize: 13.5)),
        ),
      ),
      PopupMenuItem(
        value: CategorySection.countryGroups,
        height: 34,
        child: Padding(
          padding: EdgeInsets.only(left: 10),
          child: Text('Country Group', style: TextStyle(fontSize: 13.5)),
        ),
      ),
    ],
  );
}
