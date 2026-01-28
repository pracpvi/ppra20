import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'rule_detail_screen.dart';

class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryManager>();

    return SafeArea(
      child: Column(
        children: [
          const BrandHeader(
            title: 'Browse',
            subtitle: 'All rules, clean list, zero PDF misery.',
          ),
          Expanded(
            child: store.loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: store.rules.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final r = store.rules[i];
                      return SoftCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RuleDetailScreen(ruleId: r.id)),
                        ),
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
                              child: Text(r.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
