import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_manager.dart';
import '../state/update_store.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'update_center_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryManager>();
    final updater = context.watch<UpdateStore>();

    final items = const [
      ('federal_ppra', 'Federal PPRA', 'Bundled offline'),
      ('punjab_ppra', 'Punjab PPRA', 'Bundled offline (can also update)'),
      ('sindh_sppra', 'Sindh SPPRA', 'Bundled offline (can also update)'),
      ('kp_kppra', 'KP KPPRA', 'Bundled offline (can also update)'),
      ('balochistan_bppra', 'Balochistan BPPRA', 'Bundled offline (can also update)'),
    ];

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Library',
            subtitle: 'Choose Federal or a province. Download if needed.',
            trailing: IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UpdateCenterScreen())),
              icon: const Icon(Icons.system_update_alt, color: Colors.white),
              tooltip: 'Update Center',
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SoftCard(
                  child: Row(
                    children: [
                      const Icon(Icons.verified_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Loaded: ${lib.rules.length} rule(s) • Fingerprint: ${lib.fingerprint.isEmpty ? '—' : lib.fingerprint}'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final it in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                      onTap: () => lib.switchLibrary(it.$1),
                      child: Row(
                        children: [
                          Icon(lib.currentLibraryId == it.$1 ? Icons.radio_button_checked : Icons.radio_button_off),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.$2, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                                const SizedBox(height: 3),
                                Text(it.$3),
                              ],
                            ),
                          ),
                          if ((updater.getUpdateUrl(it.$1)).trim().isNotEmpty) const Icon(Icons.cloud_done_outlined),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'All libraries are bundled for offline use. If you want updates later, paste a RAW JSON URL in Update Center (for example, GitHub raw) and the app will store the updated library on your device.',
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
