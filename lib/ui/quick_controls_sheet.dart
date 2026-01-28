import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/settings_controller.dart';

class QuickControlsSheet extends StatelessWidget {
  const QuickControlsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick controls', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('Because digging through Settings to change font size is peak human behavior.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (s) => settings.setThemeMode(s.first),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'officer', label: Text('Officer')),
                    ButtonSegment(value: 'bidder', label: Text('Bidder')),
                    ButtonSegment(value: 'student', label: Text('Student')),
                  ],
                  selected: {settings.roleLens},
                  onSelectionChanged: (s) => settings.setRoleLens(s.first),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Text('Font size', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Slider(
            value: settings.fontScale,
            min: 0.85,
            max: 1.35,
            divisions: 10,
            label: settings.fontScale.toStringAsFixed(2),
            onChanged: (v) => settings.setFontScale(v),
          ),

          const SizedBox(height: 10),
          Text('Rule reader', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Slider(
            value: settings.readerScale,
            min: 0.85,
            max: 1.60,
            divisions: 15,
            label: settings.readerScale.toStringAsFixed(2),
            onChanged: (v) => settings.setReaderScale(v),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PalDot(label: 'Serif', value: 'serif', selected: settings.readerFontFamily == 'serif', onTap: () => settings.setReaderFontFamily('serif')),
              _PalDot(label: 'Sans', value: 'sans', selected: settings.readerFontFamily == 'sans', onTap: () => settings.setReaderFontFamily('sans')),
              _PalDot(label: 'Mono', value: 'mono', selected: settings.readerFontFamily == 'mono', onTap: () => settings.setReaderFontFamily('mono')),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PalDot(label: 'Auto', value: 'auto', selected: settings.readerTextColorMode == 0, onTap: () => settings.setReaderTextColorMode(0)),
              _PalDot(label: 'Ink', value: 'ink', selected: settings.readerTextColorMode == 1, onTap: () => settings.setReaderTextColorMode(1)),
              _PalDot(label: 'Slate', value: 'slate', selected: settings.readerTextColorMode == 2, onTap: () => settings.setReaderTextColorMode(2)),
            ],
          ),
          const SizedBox(height: 6),
          Slider(
            value: settings.readerLineHeight,
            min: 1.15,
            max: 1.75,
            divisions: 12,
            label: settings.readerLineHeight.toStringAsFixed(2),
            onChanged: (v) => settings.setReaderLineHeight(v),
          ),

          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.compactDensity,
            onChanged: (v) => settings.setCompactDensity(v),
            title: const Text('Compact layout'),
            subtitle: const Text('Less scrolling. More procurement.'),
          ),

          const SizedBox(height: 6),
          Text('Palette', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PalDot(label: 'Navy', value: 'navy_teal', selected: settings.paletteKey == 'navy_teal', onTap: () => settings.setPaletteKey('navy_teal')),
              _PalDot(label: 'Green', value: 'green_gold', selected: settings.paletteKey == 'green_gold', onTap: () => settings.setPaletteKey('green_gold')),
              _PalDot(label: 'Slate', value: 'slate_blue', selected: settings.paletteKey == 'slate_blue', onTap: () => settings.setPaletteKey('slate_blue')),
            ],
          ),
        ],
      ),
    );
  }
}

class _PalDot extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _PalDot({required this.label, required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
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
