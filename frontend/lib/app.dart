import 'package:material_ui/material_ui.dart';

import 'features/landing/landing_page.dart';

class EthioRpApp extends StatelessWidget {
  const EthioRpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EthioRP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8), // Primary Blue
          primary: const Color(0xFF1D4ED8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FE),
      ),
      home: const LandingPage(),
    );
  }
}
