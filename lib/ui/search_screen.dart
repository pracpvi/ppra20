import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_manager.dart';
import '../data/models.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'rule_detail_screen.dart';
import '../state/insights_store.dart';

class SearchScreen extends StatefulWidget {
  final bool autoFocus;
  final String preset;
  const SearchScreen({super.key, this.autoFocus = false, this.preset = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _c;
  String q = '';
  SearchScope scope = SearchScope.all;
  String _lastSubmitted = '';

  @override
  void initState() {
    super.initState();
    q = widget.preset;
    _c = TextEditingController(text: widget.preset);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryManager>();
    final results = store.loading ? <PPRARule>[] : store.search(q, scope);

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Search',
            subtitle: 'Search like a human, not like a PDF.',
            trailing: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _c,
                  autofocus: widget.autoFocus,
                  onChanged: (v) => setState(() => q = v),
                  onSubmitted: (v) {
                    final t = v.trim();
                    if (t.isNotEmpty && t != _lastSubmitted) {
                      _lastSubmitted = t;
                      context.read<InsightsStore>().recordSearch();
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Rule 13, bid opening, complaint, single source…',
                    suffixIcon: q.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _c.clear();
                              setState(() => q = '');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Search scope', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _chip('All', SearchScope.all),
                          _chip('Number', SearchScope.number),
                          _chip('Title', SearchScope.title),
                          _chip('Tags', SearchScope.tags),
                          _chip('Full text', SearchScope.fullText),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (store.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 36),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  Text('${results.length} result(s)', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 10),
                  for (final r in results)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SoftCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RuleDetailScreen(ruleId: r.id, highlight: q)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _badge(context, r.ruleNumber),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                                  const SizedBox(height: 4),
                                  Text(r.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, SearchScope value) {
    final selected = scope == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => scope = value),
    );
  }

  Widget _badge(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.65),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}
