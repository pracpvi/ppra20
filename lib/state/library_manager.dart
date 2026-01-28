import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../app/settings_controller.dart';
import '../data/models.dart';

enum SearchScope { number, title, tags, fullText, all }

class LibraryManager extends ChangeNotifier {
  final SettingsController settings;

  LibraryManager(this.settings);
  final SettingsController settings;

  LibraryManager(this.settings);

  LibraryMeta? meta;

  String currentLibraryId = 'federal_ppra';
  bool loading = true;

  List<PPRARule> rules = [];
  String fingerprint = '';

  final Map<String, List<PPRARule>> _rulesCache = {};
  final Map<String, String> _fingerCache = {};

  /// Loads library metadata only (fast). Rules are loaded lazily.
  Future<void> loadMetaOnly() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final raw = await rootBundle.loadString('assets/meta/library.json');
      meta = LibraryMeta.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      meta = LibraryMeta(
        libraryName: 'PPRA Navigator',
        contentVersion: 'local',
        source: 'Bundled offline assets',
        notes: 'Offline PPRA rules library (Federal + Provinces). Verify compliance-critical decisions with the latest official PPRA notifications/publications.',
      );
    }
    // Restore last opened library.
    currentLibraryId = settings.lastLibraryId;

    // Warm the cache in the background so first navigation feels instant.
    // This avoids blocking startup on JSON parsing.
    unawaited(getRulesFor(currentLibraryId));
    loading = false;
    notifyListeners();
  }

  
  /// Loads rules for a given library id without switching the UI.
  /// Used by Compare and other tools. Results are cached in-memory.
  Future<List<PPRARule>> getRulesFor(String id) async {
    if (_rulesCache.containsKey(id)) return _rulesCache[id]!;
    // temporarily preserve current state
    final prevRules = rules;
    final prevFingerprint = fingerprint;
    final prevId = currentLibraryId;

    await _loadRulesFor(id);
    _rulesCache[id] = rules;
    _fingerCache[id] = fingerprint;

    // restore current state
    rules = prevRules;
    fingerprint = prevFingerprint;
    currentLibraryId = prevId;

    return _rulesCache[id]!;
  }

  String getFingerprintForCached(String id) => _fingerCache[id] ?? '';
Future<void> switchLibrary(String id) async {
    currentLibraryId = id;
    settings.setLastLibraryId(id);
    await reload();
  }

  Future<void> reload() async {
    loading = true;
    notifyListeners();
    await _loadRulesFor(currentLibraryId);
    loading = false;
    notifyListeners();
  }

  Future<void> _loadRulesFor(String id) async {
    // 0) In-memory cache
    if (_rulesCache.containsKey(id)) {
      rules = _rulesCache[id]!;
      fingerprint = _fingerCache[id] ?? '';
      return;
    }

    // 1) Hive binary cache (fast)
    try {
      final box = Hive.box('rules_cache');
      final cached = box.get(id);
      if (cached is Map && cached['rules'] is List) {
        final list = (cached['rules'] as List).cast<PPRARule>();
        rules = list;
        fingerprint = (cached['fingerprint'] ?? '').toString();
        _rulesCache[id] = rules;
        _fingerCache[id] = fingerprint;
        return;
      }
    } catch (_) {
      // ignore cache failures
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/libraries/$id.json');
    if (await file.exists()) {
      final raw = await file.readAsString();
      await _setRulesFromRawAsync(raw);
      _rulesCache[id] = rules;
      _fingerCache[id] = fingerprint;
      _persistHiveCache(id);
      return;
    }

    // Fall back to bundled assets if present.
    // Supports both the newer single-file federal bundle and the older multi-jurisdiction bundles.
    final assetCandidates = <String, List<String>>{
      'federal_ppra': [
        'assets/rules/ppra_rules.json',
        'assets/rules/federal.json',
      ],
      'punjab_ppra': ['assets/rules/punjab.json'],
      'sindh_sppra': ['assets/rules/sindh.json'],
      'kp_kppra': ['assets/rules/kp.json'],
      'balochistan_bppra': ['assets/rules/balochistan.json'],
    };

    final candidates = assetCandidates[id] ?? const <String>[];
    for (final path in candidates) {
      try {
        final raw = await rootBundle.loadString(path);
        await _setRulesFromRawAsync(raw);
        _rulesCache[id] = rules;
        _fingerCache[id] = fingerprint;
        _persistHiveCache(id);
        return;
      } catch (_) {
        // ignore and try next candidate
      }
    }

    rules = [];
    fingerprint = '';
    _rulesCache[id] = rules;
    _fingerCache[id] = fingerprint;
  }

  void _persistHiveCache(String id) {
    try {
      final box = Hive.box('rules_cache');
      box.put(id, {
        'fingerprint': fingerprint,
        'rules': rules,
        'ts': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (_) {
      // no-op
    }
  }

  Future<void> _setRulesFromRawAsync(String raw) async {
    // Parse big JSON off the UI thread.
    if (raw.length > 200000) {
      final parsed = await compute(_parseRulesJsonForIsolate, raw);
      rules = (parsed['rules'] as List).cast<Map<String, dynamic>>().map((e) => PPRARule.fromJson(e)).toList();
      fingerprint = (parsed['fingerprint'] ?? '').toString();
      return;
    }
    final parsed = _parseRulesJsonForIsolate(raw);
    rules = (parsed['rules'] as List).cast<Map<String, dynamic>>().map((e) => PPRARule.fromJson(e)).toList();
    fingerprint = (parsed['fingerprint'] ?? '').toString();
  }
  PPRARule? byId(String id) => rules.cast<PPRARule?>().firstWhere((r) => r!.id == id, orElse: () => null);

  List<PPRARule> search(String query, SearchScope scope) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return rules;

    bool match(PPRARule r) {
      final n = r.ruleNumber.toLowerCase();
      final t = r.title.toLowerCase();
      final g = r.tags.join(' ').toLowerCase();
      final f = r.fullText.toLowerCase();
      switch (scope) {
        case SearchScope.number:
          return n.contains(q);
        case SearchScope.title:
          return t.contains(q);
        case SearchScope.tags:
          return g.contains(q);
        case SearchScope.fullText:
          return f.contains(q);
        case SearchScope.all:
          return ('$n $t $g $f').contains(q);
      }
    }

    return rules.where(match).toList();
  }

  List<int> matchOffsets(String text, String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty || q.length < 2) return const [];
    final lower = text.toLowerCase();
    final out = <int>[];
    int start = 0;
    while (true) {
      final idx = lower.indexOf(q, start);
      if (idx < 0) break;
      out.add(idx);
      start = idx + q.length;
      if (start >= text.length) break;
    }
    return out;
  }

  String _fnv1a(String input) {
    int h = 0x811C9DC5;
    for (final c in input.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }
}

/// Runs in an isolate via `compute`.
/// Returns a map with:
/// - fingerprint: String
/// - rules: List<Map<String, dynamic>>
Map<String, dynamic> parseRulesJsonForIsolate(String raw) {
  dynamic decoded = jsonDecode(raw);

  String fnv1a(String input) {
    int h = 0x811C9DC5;
    for (final c in input.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  if (decoded is List) {
    return {
      'fingerprint': fnv1a(raw),
      'rules': decoded.cast<Map<String, dynamic>>(),
    };
  }
  if (decoded is Map<String, dynamic>) {
    // Legacy multi-doc bundle: flatten it.
    final out = <Map<String, dynamic>>[];
    decoded.forEach((key, value) {
      if (value is List) {
        for (final item in value) {
          if (item is Map) {
            out.add(item.cast<String, dynamic>());
          }
        }
      }
    });
    return {
      'fingerprint': fnv1a(raw),
      'rules': out,
    };
  }
  throw const FormatException('Unsupported rules JSON format');
}
