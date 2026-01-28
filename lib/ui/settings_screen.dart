import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/settings_controller.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'Preferences',
            subtitle: 'Make it readable. Make it fast. Make it yours.',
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
                      Text('Theme', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('System')),
                          ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (s) => settings.setThemeMode(s.first),
                      ),
                      const SizedBox(height: 18),

                      Text('Palette', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _PaletteChip(
                            label: 'Navy + Teal',
                            value: 'navy_teal',
                            selected: settings.paletteKey == 'navy_teal',
                            onTap: () => settings.setPaletteKey('navy_teal'),
                          ),
                          _PaletteChip(
                            label: 'Green + Gold',
                            value: 'green_gold',
                            selected: settings.paletteKey == 'green_gold',
                            onTap: () => settings.setPaletteKey('green_gold'),
                          ),
                          _PaletteChip(
                            label: 'Slate + Blue',
                            value: 'slate_blue',
                            selected: settings.paletteKey == 'slate_blue',
                            onTap: () => settings.setPaletteKey('slate_blue'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),
                      Text('Font size', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      Slider(
                        value: settings.fontScale,
                        min: 0.85,
                        max: 1.35,
                        divisions: 10,
                        label: settings.fontScale.toStringAsFixed(2),
                        onChanged: (v) => settings.setFontScale(v),
                      ),

                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.compactDensity,
                        onChanged: (v) => settings.setCompactDensity(v),
                        title: const Text('Compact layout'),
                        subtitle: const Text('Less scrolling. More work done.'),
                      ),

                      const SizedBox(height: 8),
                      Text('Role lens', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'officer', label: Text('Officer')),
                          ButtonSegment(value: 'bidder', label: Text('Bidder')),
                          ButtonSegment(value: 'student', label: Text('Student')),
                        ],
                        selected: {settings.roleLens},
                        onSelectionChanged: (s) => settings.setRoleLens(s.first),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rule Reader', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text('Controls for the actual legal text (not just the buttons).', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 14),
                      Text('Text size', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Slider(
                        value: settings.readerScale,
                        min: 0.85,
                        max: 1.6,
                        divisions: 15,
                        label: settings.readerScale.toStringAsFixed(2),
                        onChanged: (v) => settings.setReaderScale(v),
                      ),
                      const SizedBox(height: 6),
                      Text('Font', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _PaletteChip(
                            label: 'Serif (reading)',
                            value: 'serif',
                            selected: settings.readerFontFamily == 'serif',
                            onTap: () => settings.setReaderFontFamily('serif'),
                          ),
                          _PaletteChip(
                            label: 'Sans (clean)',
                            value: 'sans',
                            selected: settings.readerFontFamily == 'sans',
                            onTap: () => settings.setReaderFontFamily('sans'),
                          ),
                          _PaletteChip(
                            label: 'Mono (exact)',
                            value: 'mono',
                            selected: settings.readerFontFamily == 'mono',
                            onTap: () => settings.setReaderFontFamily('mono'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text('Text color', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _PaletteChip(
                            label: 'Auto',
                            value: 'auto',
                            selected: settings.readerTextColorMode == 0,
                            onTap: () => settings.setReaderTextColorMode(0),
                          ),
                          _PaletteChip(
                            label: 'Slate',
                            value: 'slate',
                            selected: settings.readerTextColorMode == 1,
                            onTap: () => settings.setReaderTextColorMode(1),
                          ),
                          _PaletteChip(
                            label: 'High contrast',
                            value: 'hc',
                            selected: settings.readerTextColorMode == 2,
                            onTap: () => settings.setReaderTextColorMode(2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text('Line spacing', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Slider(
                        value: settings.readerLineHeight,
                        min: 1.1,
                        max: 1.8,
                        divisions: 14,
                        label: settings.readerLineHeight.toStringAsFixed(2),
                        onChanged: (v) => settings.setReaderLineHeight(v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.insights_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Insights are local (on your phone). If you later connect Firebase Analytics, you can see city-level stats without collecting anything “creepy”.',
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

class _PaletteChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _PaletteChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? cs.primary : cs.surfaceContainerHighest.withOpacity(0.45),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : cs.onSurface,
              ),
        ),
      ),
    );
  }
}
