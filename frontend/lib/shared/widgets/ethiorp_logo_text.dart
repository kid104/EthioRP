import 'package:material_ui/material_ui.dart';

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
      Color(0xFF009A44), // Green
      Color(0xFFFED100), // Yellow
      Color(0xFFD62828), // Red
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
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
