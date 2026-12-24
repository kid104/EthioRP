import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

class EthioRpLogoText extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;

  const EthioRpLogoText({
    super.key,
    this.fontSize = 24,
    this.fontWeight = FontWeight.w800,
  });

  static const LinearGradient ethioGradient = LinearGradient(
    colors: [
      AppTheme.ethioGreen, // Green
      AppTheme.ethioYellow, // Yellow
      AppTheme.ethioRed, // Red
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => ethioGradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(
        'EthioRP',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: AppTheme.textOnPrimary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
