import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/insights_store.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InsightsStore>();
    final top = store.topRules.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top5 = top.take(8).toList();

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Insights',
            subtitle: 'Local stats. No weird tracking. Just dopamine.',
            trailing: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(child: _Metric(label: 'Opens', value: store.opens.toString(), icon: Icons.menu_book_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _Metric(label: 'Searches', value: store.searches.toString(), icon: Icons.search)),
                    const SizedBox(width: 12),
                    Expanded(child: _Metric(label: 'Compares', value: store.compares.toString(), icon: Icons.compare_arrows)),
                  ],
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Most opened rules', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      if (top5.isEmpty)
                        Text('Nothing yet. Open a few rules and come back.',
                            style: Theme.of(context).textTheme.bodyMedium)
                      else
                        ...top5.map((e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(child: Text(e.key, style: Theme.of(context).textTheme.bodyMedium)),
                                  Text(e.value.toString(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w900)),
                                ],
                              ),
                            )),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_city_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'City-level insights need an analytics backend (Firebase Analytics works). This build intentionally keeps everything local, so it can run offline and not freak people out.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    await store.reset();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Insights cleared. Fresh dopamine incoming.')));
                    }
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset insights'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _Metric({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SoftCard(
      child: Row(
        children: [
          Icon(icon, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
