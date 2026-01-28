import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class UpdateStore extends ChangeNotifier {
  bool checking = false;
  String lastMessage = '';
  Map<String, dynamic> sources = {};

  Future<void> loadSources() async {
    final raw = await rootBundle.loadString('assets/meta/update_sources.json');
    sources = jsonDecode(raw) as Map<String, dynamic>;
    await _loadOverrideIfAny();
    notifyListeners();
  }

  String getUpdateUrl(String libraryId) {
    final entry = sources[libraryId];
    if (entry is Map<String, dynamic>) return (entry['updateUrl'] ?? '') as String;
    return '';
  }

  Future<void> setUpdateUrl(String libraryId, String url) async {
    final entry = sources[libraryId];
    if (entry is Map<String, dynamic>) {
      entry['updateUrl'] = url.trim();
      notifyListeners();
      await _saveOverride();
    }
  }

  Future<void> _saveOverride() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/update_sources_override.json');
    await file.writeAsString(jsonEncode(sources));
  }

  Future<void> _loadOverrideIfAny() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/update_sources_override.json');
    if (await file.exists()) {
      try {
        sources = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      } catch (_) {}
    }
  }

  Future<bool> downloadLibraryJson(String libraryId) async {
    final url = getUpdateUrl(libraryId);
    if (url.trim().isEmpty) {
      lastMessage = 'No update URL set for this library.';
      notifyListeners();
      return false;
    }

    checking = true;
    lastMessage = 'Downloading…';
    notifyListeners();

    try {
      final res = await http.get(Uri.parse(url.trim()));
      if (res.statusCode != 200) {
        lastMessage = 'Download failed: HTTP ${res.statusCode}';
        checking = false;
        notifyListeners();
        return false;
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! List) {
        lastMessage = 'Downloaded file is not a JSON list of rules.';
        checking = false;
        notifyListeners();
        return false;
      }

      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/libraries');
      if (!await folder.exists()) await folder.create(recursive: true);
      final file = File('${folder.path}/$libraryId.json');
      await file.writeAsString(res.body);

      lastMessage = 'Updated: saved ${decoded.length} rule(s) for $libraryId.';
      checking = false;
      notifyListeners();
      return true;
    } catch (e) {
      lastMessage = 'Download error: $e';
      checking = false;
      notifyListeners();
      return false;
    }
  }
}
