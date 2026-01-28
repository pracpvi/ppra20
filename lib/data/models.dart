class LibraryMeta {
  final String libraryName;
  final String contentVersion;
  final String source;
  final String notes;

  LibraryMeta({
    required this.libraryName,
    required this.contentVersion,
    required this.source,
    required this.notes,
  });

  factory LibraryMeta.fromJson(Map<String, dynamic> j) => LibraryMeta(
        libraryName: (j['libraryName'] ?? '') as String,
        contentVersion: (j['contentVersion'] ?? '') as String,
        source: (j['source'] ?? '') as String,
        notes: (j['notes'] ?? '') as String,
      );
}

class PPRARule {
  final String id;
  final String ruleNumber;
  final String title;
  final String summary;
  final String fullText;
  final List<String> tags;
  final String officialSourceUrl;
  final String sourcePdf;

  PPRARule({
    required this.id,
    required this.ruleNumber,
    required this.title,
    required this.summary,
    required this.fullText,
    required this.tags,
    required this.officialSourceUrl,
    required this.sourcePdf,
  });

  factory PPRARule.fromJson(Map<String, dynamic> j) => PPRARule(
        id: (j['id'] ?? '') as String,
        ruleNumber: (j['ruleNumber'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        summary: (j['summary'] ?? '') as String,
        fullText: (j['fullText'] ?? '') as String,
        tags: ((j['tags'] ?? []) as List).map((e) => e.toString()).toList(),
        officialSourceUrl: (j['officialSourceUrl'] ?? '') as String,
        sourcePdf: (j['sourcePdf'] ?? '') as String,
      );
}

class Checklist {
  final String stage;
  final List<String> items;
  Checklist({required this.stage, required this.items});
}

class GlossaryItem {
  final String term;
  final String meaning;
  GlossaryItem({required this.term, required this.meaning});
}
