import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/update_store.dart';
import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

class UpdateCenterScreen extends StatefulWidget {
  const UpdateCenterScreen({super.key});

  @override
  State<UpdateCenterScreen> createState() => _UpdateCenterScreenState();
}

class _UpdateCenterScreenState extends State<UpdateCenterScreen> {
  final _controllers = <String, TextEditingController>{};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final updater = context.watch<UpdateStore>();
    final lib = context.watch<LibraryManager>();
    final ids = ['federal_ppra', 'punjab_ppra', 'sindh_sppra', 'kp_kppra', 'balochistan_bppra'];

    TextEditingController ctrl(String id) =>
        _controllers.putIfAbsent(id, () => TextEditingController(text: updater.getUpdateUrl(id)));

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Update Center',
            subtitle: 'Download libraries + keep them offline.',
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.tips_and_updates_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Paste a RAW JSON URL for each library. The JSON must be a list of rules (same schema as the federal file). Example: GitHub raw file URL.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final id in ids)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(id, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: ctrl(id),
                            decoration: const InputDecoration(
                              hintText: 'https://raw.githubusercontent.com/.../rules.json',
                              prefixIcon: Icon(Icons.link),
                            ),
                            onChanged: (v) => updater.setUpdateUrl(id, v),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  icon: updater.checking
                                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                      : const Icon(Icons.download),
                                  label: const Text('Download / Update'),
                                  onPressed: updater.checking
                                      ? null
                                      : () async {
                                          final ok = await updater.downloadLibraryJson(id);
                                          if (ok && lib.currentLibraryId == id) {
                                            await lib.reload();
                                          }
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(updater.lastMessage)));
                                          }
                                        },
                                ),
                              ),
                            ],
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
