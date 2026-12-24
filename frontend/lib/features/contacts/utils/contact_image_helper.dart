import 'dart:convert';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';

class ContactImageHelper {
  /// Returns a [MemoryImage] for Base64 data URIs or a [NetworkImage] for URLs.
  static ImageProvider? imageProviderFromValue(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    if (value.startsWith('data:image')) {
      try {
        final commaIdx = value.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(value.substring(commaIdx + 1));
          return MemoryImage(bytes);
        }
      } catch (_) {
        return null;
      }
    }
    return NetworkImage(value);
  }

  /// Decodes raw bytes from a Base64 data URI, or returns null.
  static Uint8List? decodeDataUriBytes(String? raw) {
    if (raw == null || !raw.startsWith('data:image')) return null;
    try {
      final idx = raw.indexOf(',');
      if (idx == -1) return null;
      return base64Decode(raw.substring(idx + 1));
    } catch (_) {
      return null;
    }
  }

  /// Builds a data URI from raw image bytes and a file extension.
  static String encodeToDataUri(Uint8List bytes, String? extension) {
    final ext = (extension ?? 'png').toLowerCase();
    final mime = switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/png',
    };
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }
}
