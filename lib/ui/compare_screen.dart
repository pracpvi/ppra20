import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../app/settings_controller.dart';
import '../data/models.dart';
import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

enum CompareLayout { sideBySide, stacked, diff, summary }

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  CompareLayout _layout = CompareLayout.sideBySide;
  bool _syncScroll = true;
  bool _matchByNumber = true;

  String _leftLib = 'federal_ppra';
  String _rightLib = 'punjab_ppra';

  PPRARule? _leftRule;
  PPRARule? _rightRule;

  final _leftScroll = ScrollController();
  final _rightScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _leftScroll.addListener(() {
      if (!_syncScroll) return;
      if (!_rightScroll.hasClients) return;
      final max = _rightScroll.position.maxScrollExtent;
      final target = min(max, _leftScroll.offset);
      if ((_rightScroll.offset - target).abs() > 12) {
        _rightScroll.jumpTo(target);
      }
    });
    _rightScroll.addListener(() {
      if (!_syncScroll) return;
      if (!_leftScroll.hasClients) return;
      final max = _leftScroll.position.maxScrollExtent;
      final target = min(max, _rightScroll.offset);
      if ((_leftScroll.offset - target).abs() > 12) {
        _leftScroll.jumpTo(target);
      }
    });
  }

  @override
  void dispose() {
    _leftScroll.dispose();
    _rightScroll.dispose();
    super.dispose();
  }

  TextStyle _readerStyle(BuildContext context) {
    final settings = context.watch<SettingsController>();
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

    return font.copyWith(fontSize: size, height: settings.readerLineHeight, color: color);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryManager>();
    final libs = store.libraries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Rules'),
        actions: [
          IconButton(
            tooltip: 'Match by rule number',
            icon: Icon(_matchByNumber ? Icons.link : Icons.link_off),
            onPressed: () => setState(() => _matchByNumber = !_matchByNumber),
          ),
          IconButton(
            tooltip: 'Sync scroll',
            icon: Icon(_syncScroll ? Icons.sync_alt : Icons.swap_horiz),
            onPressed: () => setState(() => _syncScroll = !_syncScroll),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const BrandHeader(
            title: 'Rule Comparison',
            subtitle:
                'Pick any two rules (same or different PPRA). Switch layouts to make the differences obvious for a normal human brain.',
          ),
          const SizedBox(height: 12),
          _selectors(context, libs),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Layout', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _layoutChip('Side by side', CompareLayout.sideBySide),
                    _layoutChip('Stacked', CompareLayout.stacked),
                    _layoutChip('Diff highlight', CompareLayout.diff),
                    _layoutChip('Change summary', CompareLayout.summary),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (store.loading) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          ] else ...[
            _result(context),
          ],
        ],
      ),
    );
  }

  Widget _layoutChip(String label, CompareLayout value) {
    return ChoiceChip(
      label: Text(label),
      selected: _layout == value,
      onSelected: (_) => setState(() => _layout = value),
    );
  }

  Widget _selectors(BuildContext context, List<LibraryMeta> libs) {
    final store = context.read<LibraryManager>();

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pick PPRA + Rule', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _libraryDropdown(
                  label: 'Left (PPRA)',
                  value: _leftLib,
                  libs: libs,
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() {
                      _leftLib = v;
                      _leftRule = null;
                    });
                    await store.switchLibrary(v);
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _libraryDropdown(
                  label: 'Right (PPRA)',
                  value: _rightLib,
                  libs: libs,
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() {
                      _rightLib = v;
                      _rightRule = null;
                    });
                    await store.getRulesFor(v);
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _rulePicker(
                  context,
                  label: 'Left rule',
                  libraryId: _leftLib,
                  selected: _leftRule,
                  onPick: (r) async {
                    setState(() => _leftRule = r);
                    if (_matchByNumber && r != null) {
                      final rightList = await store.getRulesFor(_rightLib);
                      final match = rightList.firstWhere(
                        (x) => x.ruleNumber.trim() == r.ruleNumber.trim(),
                        orElse: () => PPRARule(
                          id: '',
                          ruleNumber: '',
                          title: '',
                          summary: '',
                          fullText: '',
                          tags: const [],
                          officialSourceUrl: '',
                          sourcePdf: '',
                        ),
                      );
                      setState(() => _rightRule = match.id.isEmpty ? null : match);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _rulePicker(
                  context,
                  label: 'Right rule',
                  libraryId: _rightLib,
                  selected: _rightRule,
                  onPick: (r) => setState(() => _rightRule = r),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _libraryDropdown({
    required String label,
    required String value,
    required List<LibraryMeta> libs,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      value: value,
      items: [
        for (final l in libs)
          DropdownMenuItem(
            value: l.id,
            child: Text(l.title, overflow: TextOverflow.ellipsis),
          )
      ],
      onChanged: onChanged,
    );
  }

  Widget _rulePicker(
    BuildContext context, {
    required String label,
    required String libraryId,
    required PPRARule? selected,
    required ValueChanged<PPRARule?> onPick,
  }) {
    final store = context.read<LibraryManager>();

    return FutureBuilder<List<PPRARule>>(
      future: store.getRulesFor(libraryId),
      builder: (context, snap) {
        final rules = snap.data ?? const <PPRARule>[];
        return Autocomplete<PPRARule>(
          initialValue: TextEditingValue(
            text: selected == null ? '' : '${selected.ruleNumber}  ${selected.title}',
          ),
          displayStringForOption: (r) => '${r.ruleNumber}  ${r.title}',
          optionsBuilder: (TextEditingValue text) {
            final q = text.text.trim().toLowerCase();
            if (q.isEmpty) return const Iterable<PPRARule>.empty();
            return rules.where((r) {
              return r.ruleNumber.toLowerCase().contains(q) || r.title.toLowerCase().contains(q);
            }).take(30);
          },
          fieldViewBuilder: (context, ctrl, focusNode, _) {
            return TextFormField(
              controller: ctrl,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: label,
                hintText: 'Search by rule number or title',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    ctrl.clear();
                    onPick(null);
                  },
                ),
              ),
            );
          },
          onSelected: (r) => onPick(r),
        );
      },
    );
  }

  Widget _result(BuildContext context) {
    if (_leftRule == null || _rightRule == null) {
      return SoftCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Pick two rules to compare.\n\nTip: toggle “Match by rule number” if you want the app to auto-find the closest equivalent rule on the right.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final left = _leftRule!;
    final right = _rightRule!;

    switch (_layout) {
      case CompareLayout.sideBySide:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _rulePanel(context, title: 'Left', rule: left, controller: _leftScroll)),
            const SizedBox(width: 12),
            Expanded(child: _rulePanel(context, title: 'Right', rule: right, controller: _rightScroll)),
          ],
        );
      case CompareLayout.stacked:
        return Column(
          children: [
            _rulePanel(context, title: 'Left', rule: left, controller: _leftScroll),
            const SizedBox(height: 12),
            _rulePanel(context, title: 'Right', rule: right, controller: _rightScroll),
          ],
        );
      case CompareLayout.diff:
        return _diffPanel(context, left: left, right: right);
      case CompareLayout.summary:
        return _summaryPanel(context, left: left, right: right);
    }
  }

  Widget _rulePanel(BuildContext context, {required String title, required PPRARule rule, required ScrollController controller}) {
    return SoftCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$title • Rule ${rule.ruleNumber}', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(rule.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SizedBox(
              height: 420,
              child: Scrollbar(
                controller: controller,
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(rule.fullText, style: _readerStyle(context)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _diffPanel(BuildContext context, {required PPRARule left, required PPRARule right}) {
    final a = left.fullText.split('\n');
    final b = right.fullText.split('\n');
    final maxLen = max(a.length, b.length);

    final cs = Theme.of(context).colorScheme;
    final textStyle = _readerStyle(context);

    return SoftCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Diff highlight', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            Text('Lines that differ are highlighted. This is not a legal-grade diff engine. It is a sanity helper.',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            SizedBox(
              height: 520,
              child: ListView.builder(
                itemCount: maxLen,
                itemBuilder: (context, i) {
                  final la = i < a.length ? a[i] : '';
                  final lb = i < b.length ? b[i] : '';
                  final different = la.trim() != lb.trim();
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: different ? cs.primaryContainer.withValues(alpha: 0.35) : cs.surfaceContainerHighest,
                            ),
                            child: Text(la, style: textStyle),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: different ? cs.tertiaryContainer.withValues(alpha: 0.35) : cs.surfaceContainerHighest,
                            ),
                            child: Text(lb, style: textStyle),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryPanel(BuildContext context, {required PPRARule left, required PPRARule right}) {
    final a = left.fullText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final b = right.fullText.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final setA = a.toSet();
    final setB = b.toSet();
    final onlyA = setA.difference(setB).toList();
    final onlyB = setB.difference(setA).toList();

    return SoftCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Change summary', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _metric(context, 'Unique lines (Left)', setA.length),
                _metric(context, 'Unique lines (Right)', setB.length),
                _metric(context, 'Only in Left', onlyA.length),
                _metric(context, 'Only in Right', onlyB.length),
              ],
            ),
            const SizedBox(height: 14),
            ExpansionTile(
              title: Text('Only in Left (${onlyA.length})'),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(onlyA.take(80).join('\n\n'), style: _readerStyle(context)),
                )
              ],
            ),
            ExpansionTile(
              title: Text('Only in Right (${onlyB.length})'),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(onlyB.take(80).join('\n\n'), style: _readerStyle(context)),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String label, int value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          Text('$value', style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}
