import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

class AboutLibraryScreen extends StatelessWidget {
  const AboutLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final meta = context.watch<LibraryManager>().meta;

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Library',
            subtitle: 'What’s bundled offline and how fresh it is.',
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
                      Text(meta?.libraryName ?? 'Loading…', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      Text('Content version: ${meta?.contentVersion ?? '—'}'),
                      const SizedBox(height: 6),
                      Text('Source: ${meta?.source ?? '—'}'),
                      const SizedBox(height: 12),
                      Text(meta?.notes ?? ''),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This is a reference tool. For compliance decisions, verify against the latest PPRA notification/publication.',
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
