import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

import '../state/library_manager.dart';
import '../state/bookmarks_store.dart';
import '../state/notes_store.dart';
import '../state/insights_store.dart';
import '../app/settings_controller.dart';
import '../data/models.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

class RuleDetailScreen extends StatefulWidget {
  final String ruleId;
  final String highlight;
  const RuleDetailScreen({super.key, required this.ruleId, this.highlight = ''});

  @override
  State<RuleDetailScreen> createState() => _RuleDetailScreenState();
}

class _RuleDetailScreenState extends State<RuleDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _scroll = ScrollController();
  int _hitIndex = 0;
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryManager>();
    final bookmarks = context.watch<BookmarksStore>();
    final notes = context.watch<NotesStore>();
    final rule = store.byId(widget.ruleId);

    if (rule == null) {
      return const Scaffold(body: Center(child: Text('Rule not found.')));
    }

    if (!_recorded) {
      _recorded = true;
      final key = '${store.currentLibraryId.toUpperCase()} • Rule ${rule.ruleNumber}';
      // Local-only insights.
      context.read<InsightsStore>().recordOpen(key);
    }


    final saved = bookmarks.isSaved(rule.id);
    final hasNote = notes.hasNote(rule.id);

    final shareText = '''
${rule.ruleNumber} • ${rule.title}

Summary:
${rule.summary}

Official text:
${rule.fullText}

Source:
${rule.officialSourceUrl}
PDF:
${rule.sourcePdf}
''';

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: rule.ruleNumber,
            subtitle: rule.title,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Notes',
                  icon: Icon(hasNote ? Icons.sticky_note_2 : Icons.sticky_note_2_outlined, color: Colors.white),
                  onPressed: () => _openNotes(context, rule.id),
                ),
                IconButton(
                  tooltip: 'Bookmark',
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline, color: Colors.white),
                  onPressed: () => bookmarks.toggle(rule.id),
                ),
                IconButton(
                  tooltip: 'Share',
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: () => Share.share(shareText),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.maybePop(context),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tab,
            tabs: const [
              Tab(text: 'Summary'),
              Tab(text: 'Official text'),
              Tab(text: 'Sources'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _SummaryTab(rule: rule),
                _TextTab(rule: rule, highlight: widget.highlight, store: store, scroll: _scroll, onNextHit: _nextHit),
                _SourcesTab(rule: rule),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _nextHit(List<int> hits) {
    if (hits.isEmpty) return;
    _hitIndex = (_hitIndex + 1) % hits.length;

    final pos = hits[_hitIndex];
    final approxPixels = (pos / 3).clamp(0, 200000).toDouble();
    _scroll.animateTo(
      approxPixels,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  Future<void> _openNotes(BuildContext context, String ruleId) async {
    final notes = context.read<NotesStore>();
    final c = TextEditingController(text: notes.noteFor(ruleId));
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 10,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Notes', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            TextField(
              controller: c,
              maxLines: 8,
              decoration: const InputDecoration(hintText: 'Write your note here…'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Save'),
                    onPressed: () async {
                      await notes.setNote(ruleId, c.text);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryTab extends StatelessWidget {
  final PPRARule rule;
  const _SummaryTab({required this.rule});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Plain-English meaning', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(rule.summary),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.tag),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in rule.tags.take(12)) Chip(label: Text(t)),
                    if (rule.tags.isEmpty) Text('No tags yet.', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TextTab extends StatelessWidget {
  final PPRARule rule;
  final String highlight;
  final LibraryManager store;
  final ScrollController scroll;
  final void Function(List<int> hits) onNextHit;

  const _TextTab({required this.rule, required this.highlight, required this.store, required this.scroll, required this.onNextHit});

  @override
  Widget build(BuildContext context) {
    final q = highlight.trim();
    final hits = store.matchOffsets(rule.fullText, q);

    return ListView(
      controller: scroll,
      padding: const EdgeInsets.all(16),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Official text', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                  const Spacer(),
                  if (hits.isNotEmpty)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.south),
                      label: Text('Next hit (${hits.length})'),
                      onPressed: () => onNextHit(hits),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _HighlightedText(text: rule.fullText, query: q),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: rule.fullText));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied')));
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourcesTab extends StatelessWidget {
  final PPRARule rule;
  const _SourcesTab({required this.rule});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.link),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Official source links', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    if (rule.officialSourceUrl.trim().isNotEmpty)
                      FilledButton.icon(
                        icon: const Icon(Icons.public),
                        label: const Text('Open official page'),
                        onPressed: () async {
                          final uri = Uri.parse(rule.officialSourceUrl);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    const SizedBox(height: 10),
                    if (rule.sourcePdf.trim().isNotEmpty)
                      FilledButton.icon(
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Open source PDF'),
                        onPressed: () async {
                          final uri = Uri.parse(rule.sourcePdf);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    if (rule.officialSourceUrl.trim().isEmpty && rule.sourcePdf.trim().isEmpty)
                      Text('No links attached for this rule yet.', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  const _HighlightedText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty || query.length < 2) return Text(text);

    final lower = text.toLowerCase();
    final q = query.toLowerCase();

    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lower.indexOf(q, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx)));
      spans.add(TextSpan(
        text: text.substring(idx, idx + q.length),
        style: TextStyle(
          backgroundColor: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.95),
          fontWeight: FontWeight.w900,
        ),
      ));
      start = idx + q.length;
      if (start >= text.length) break;
    }

    return RichText(
      text: TextSpan(
        style: _readerStyle(context),
        children: spans,
      ),
    );
  }

  TextStyle _readerStyle(BuildContext context) {
    final settings = context.read<SettingsController>();
    final base = Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 16);
    final size = (base.fontSize ?? 16.0) * settings.readerScale;
    final color = settings.readerTextColorMode == 0
        ? Theme.of(context).colorScheme.onSurface
        : Color(settings.readerTextColorArgb);

    TextStyle font;
    switch (settings.readerFontFamily) {
      case 'mono':
        font = GoogleFonts.sourceCodePro();
        break;
      case 'sans':
        font = GoogleFonts.inter();
        break;
      case 'serif':
      default:
        font = GoogleFonts.sourceSerif4();
        break;
    }

    return font.copyWith(
      fontSize: size,
      height: settings.readerLineHeight,
      color: color,
    );
  }
}
