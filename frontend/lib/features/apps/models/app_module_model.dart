import 'package:material_ui/material_ui.dart';

class AppModuleModel {
  final String key;
  final String technicalName;
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final bool isInstalled;
  final int? shellIndex; // Maps to AppShell _selectedIndex (e.g. 2 = Contacts, 3 = Employees)

  const AppModuleModel({
    required this.key,
    required this.technicalName,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    this.isInstalled = false,
    this.shellIndex,
  });

  AppModuleModel copyWith({bool? isInstalled}) {
    return AppModuleModel(
      key: key,
      technicalName: technicalName,
      title: title,
      description: description,
      icon: icon,
      iconColor: iconColor,
      isInstalled: isInstalled ?? this.isInstalled,
      shellIndex: shellIndex,
    );
  }
}
