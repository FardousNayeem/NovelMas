import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

import 'log.dart';
import 'platform_caps.dart';

/// Hands a file or folder to the desktop's default app: the file manager for
/// a folder, the PDF viewer for a PDF.
///
/// Desktop only. Android forbids `file:` URIs between apps, and the share
/// sheet already covers it there.
abstract final class SystemOpen {
  static bool get available => !PlatformCaps.hasScopedStorage;

  /// Returns false when the path is missing or no app took it.
  static Future<bool> path(String path) async {
    if (!available) return false;
    final exists = await File(path).exists() || await Directory(path).exists();
    if (!exists) return false;
    try {
      return await launchUrl(Uri.file(path));
    } catch (e) {
      Log.warn('open', 'Could not open $path', e);
      return false;
    }
  }
}
