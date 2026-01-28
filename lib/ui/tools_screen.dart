import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/tools_store.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ToolsStore>();

    return SafeArea(
      child: Column(
        children: [
          const BrandHeader(
            title: 'Tools',
            subtitle: 'Checklists + glossary. Practical stuff.',
          ),
          Expanded(
            child: store.loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text('Procurement checklists', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      for (final c in store.checklists)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SoftCard(
                            child: ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              childrenPadding: const EdgeInsets.only(bottom: 10),
                              title: Text(c.stage, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                              children: [
                                for (final item in c.items)
                                  ListTile(
                                    dense: true,
                                    leading: const Icon(Icons.check_circle_outline),
                                    title: Text(item),
                                  )
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text('Glossary', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      for (final g in store.glossary)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SoftCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.menu_book),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(g.term, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                                      const SizedBox(height: 4),
                                      Text(g.meaning),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
