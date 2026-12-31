import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/landing/landing_page.dart';

class EthioRpApp extends StatelessWidget {
  const EthioRpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.themeNotifier,
      builder: (_, isDark, __) {
        return MaterialApp(
          title: 'EthioRP',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          home: const LandingPage(),
        );
      },
    );
  }
}
