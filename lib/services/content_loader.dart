import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/content.dart';

/// Loads the bundled content for one language from
/// `assets/content/<localeCode>.json`. Everything is offline; the app has
/// no accounts and no server in v1.
class ContentLoader {
  const ContentLoader._();

  /// Languages with real, reviewed content. Add a code here only after its
  /// JSON file contains actual translated content (en/ru are TODO stubs).
  static const List<String> availableLocales = <String>['ar'];

  static Future<AppContent> load(String localeCode) async {
    final raw = await rootBundle.loadString(
      'assets/content/$localeCode.json',
    );
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Content file is not a JSON object.');
    }
    return AppContent.fromJson(decoded);
  }
}
