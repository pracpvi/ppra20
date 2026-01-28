import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'components/pill.dart';
import 'search_screen.dart';
import 'about_library_screen.dart';
import 'settings_screen.dart';
import 'quick_controls_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lm = context.watch<LibraryManager>();
    final lib = lm.meta;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'PPRA Navigator',
            subtitle: 'Federal + Provincial PPRA. Fast search. Clean comparisons.',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  icon: const Icon(Icons.settings_outlined, color: Colors.white),
                ),
                IconButton(
                  tooltip: 'Library info',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutLibraryScreen())),
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                ),
                IconButton(
                  tooltip: 'Quick controls',
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    builder: (_) => const QuickControlsSheet(),
                  ),
                  icon: const Icon(Icons.tune, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SoftCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Search, bookmark, annotate.',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      Pill(text: '${lib?.libraryName ?? 'Library'} • ${lm.rules.length} rules', icon: Icons.account_balance),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                SoftCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen(autoFocus: true))),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: scheme.tertiaryContainer.withOpacity(0.75),
                        ),
                        child: const Icon(Icons.search, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Find a Rule', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text('Rule number, keywords, or full text', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Text('Popular shortcuts', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final q in const ['Rule 13', 'Bid opening', 'Bid security', 'Evaluation', 'Single source', 'Emergency', 'Complaint', 'Blacklisting'])
                      ActionChip(
                        label: Text(q),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen(preset: q, autoFocus: true))),
                      ),
                  ],
                ),

                const SizedBox(height: 18),
                SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.offline_bolt_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Offline-first: search and read even with zero signal on site.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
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
