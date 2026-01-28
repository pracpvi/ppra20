import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:url_launcher/url_launcher.dart';

import 'components/brand_header.dart';
import 'components/soft_card.dart';

class TenderTrackerScreen extends StatefulWidget {
  const TenderTrackerScreen({super.key});

  @override
  State<TenderTrackerScreen> createState() => _TenderTrackerScreenState();
}

class _TenderTrackerScreenState extends State<TenderTrackerScreen> {
  final _box = Hive.box('settings');
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    final raw = _box.get('tenders', defaultValue: []) as List;
    items = raw.cast<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> _save() async {
    await _box.put('tenders', items);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Tender Tracker',
            subtitle: 'Save links. Avoid missing deadlines.',
            trailing: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quick links', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _chip('PPRA (Federal)', 'https://www.ppra.org.pk/'),
                          _chip('EPADS', 'https://www.eprocure.gov.pk/'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text('Saved tenders', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
                    FilledButton.icon(icon: const Icon(Icons.add), label: const Text('Add'), onPressed: _addItem),
                  ],
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  SoftCard(
                    child: Row(
                      children: const [
                        Icon(Icons.bookmark_add_outlined),
                        SizedBox(width: 10),
                        Expanded(child: Text('No tenders saved. Add a title + link.')),
                      ],
                    ),
                  ),
                for (int i = 0; i < items.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                      child: Row(
                        children: [
                          const Icon(Icons.gavel_outlined),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(items[i]['title'] ?? 'Untitled', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                                const SizedBox(height: 3),
                                Text(items[i]['url'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          IconButton(onPressed: () => _open(items[i]['url'] ?? ''), icon: const Icon(Icons.open_in_new)),
                          IconButton(
                            onPressed: () async {
                              items.removeAt(i);
                              await _save();
                            },
                            icon: const Icon(Icons.delete_outline),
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

  Widget _chip(String label, String url) => ActionChip(label: Text(label), onPressed: () => _open(url));

  Future<void> _open(String url) async {
    if (url.trim().isEmpty) return;
    final uri = Uri.parse(url.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _addItem() async {
    final t = TextEditingController();
    final u = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add tender link', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            TextField(controller: t, decoration: const InputDecoration(prefixIcon: Icon(Icons.title), hintText: 'Title')),
            const SizedBox(height: 10),
            TextField(controller: u, decoration: const InputDecoration(prefixIcon: Icon(Icons.link), hintText: 'URL')),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      items.add({'title': t.text.trim(), 'url': u.text.trim()});
                      await _save();
                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text('Save'),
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
