import 'package:flutter/material.dart';

import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'tools_screen.dart';
import 'saved_screen.dart';
import 'compare_screen.dart';
import 'tender_tracker_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const BrandHeader(
            title: 'More',
            subtitle: 'Everything else that makes life easier.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _tile(context, icon: Icons.bookmark_outline, title: 'Saved', subtitle: 'Bookmarks & notes', page: const SavedScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.auto_awesome_outlined, title: 'Tools', subtitle: 'Checklists + glossary', page: const ToolsScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.compare_arrows, title: 'Compare', subtitle: 'Side-by-side rules', page: const CompareScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.gavel_outlined, title: 'Tender Tracker', subtitle: 'Save tender links', page: const TenderTrackerScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.bar_chart_outlined, title: 'Insights', subtitle: 'Usage stats (local, anonymous)', page: const InsightsScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.tune, title: 'Settings', subtitle: 'Dark mode + font size', page: const SettingsScreen()),
                const SizedBox(height: 14),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('StrucArch Pakistan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      const Text('PPRA Navigator is a StrucArch Pakistan product.\nDeveloped by Saud Afzal.'),
                      const SizedBox(height: 6),
                      Text('Visit: strucarchpakistan.com', style: Theme.of(context).textTheme.bodySmall),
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

  Widget _tile(BuildContext context, {required IconData icon, required String title, required String subtitle, required Widget page}) {
    return SoftCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(subtitle),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
