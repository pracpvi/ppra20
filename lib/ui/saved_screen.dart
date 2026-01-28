import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/bookmarks_store.dart';
import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'rule_detail_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.watch<BookmarksStore>();
    final rules = context.watch<LibraryManager>();
    final ids = bookmarks.ids;

    return SafeArea(
      child: Column(
        children: [
          const BrandHeader(
            title: 'Saved',
            subtitle: 'Bookmarks for when you need receipts.',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ids.isEmpty
                  ? SoftCard(
                      child: Row(
                        children: [
                          const Icon(Icons.bookmark_outline),
                          const SizedBox(width: 10),
                          Expanded(child: Text('No bookmarks yet. Open a rule and hit the bookmark icon.')),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: ids.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final r = rules.byId(ids[i]);
                        if (r == null) return const SizedBox.shrink();
                        return SoftCard(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RuleDetailScreen(ruleId: r.id))),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.65),
                                ),
                                child: Text(r.ruleNumber, style: Theme.of(context).textTheme.labelLarge),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                                    const SizedBox(height: 2),
                                    Text(r.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
