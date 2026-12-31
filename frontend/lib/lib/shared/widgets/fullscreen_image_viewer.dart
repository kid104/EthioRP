import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';

/// Displays an [ImageProvider] full screen with pinch-to-zoom and a back button.
class FullscreenImageViewer extends StatelessWidget {
  final ImageProvider imageProvider;
  final String? title;

  const FullscreenImageViewer({
    super.key,
    required this.imageProvider,
    this.title,
  });

  static Future<void> open(
    BuildContext context, {
    required ImageProvider imageProvider,
    String? title,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FullscreenImageViewer(
          imageProvider: imageProvider,
          title: title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.textDark,
      appBar: AppBar(
        backgroundColor: AppTheme.textDark,
        foregroundColor: AppTheme.textOnPrimary,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Go back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: title != null && title!.trim().isNotEmpty
            ? Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Image(
                  image: imageProvider,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            
          ],
        ),
      ),
    );
  }
}
