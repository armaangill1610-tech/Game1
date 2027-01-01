import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final GameController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _jsonCtrl = TextEditingController();
  String? _status;

  @override
  void initState() {
    super.initState();
    _jsonCtrl.text = widget.controller.exportRosterJson();
  }

  @override
  void dispose() {
    _jsonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionHeader(title: 'STADIUM COLOR THEME'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppThemeStyle.values.map((style) {
            final selected = c.themeStyle == style;
            return ChoiceChip(
              avatar: CircleAvatar(
                backgroundColor: style.primaryColor,
                radius: 8,
              ),
              label: Text(style.label),
              selected: selected,
              onSelected: (_) => c.setThemeStyle(style),
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        const SectionHeader(
          title: 'CUSTOM ROSTER JSON',
          trailing: 'Import / Export',
        ),
        const SizedBox(height: 6),
        const Text(
          'Edit or paste your own custom JSON squad list (name, role, age, batting, bowling, fielding).',
          style: TextStyle(fontSize: 12.5, color: PitchlineColors.textSecondary),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _jsonCtrl,
          maxLines: 10,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
          decoration: InputDecoration(
            filled: true,
            fillColor: PitchlineColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: PitchlineColors.border),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  final ok = c.importRosterJson(_jsonCtrl.text);
                  setState(() {
                    _status = ok
                        ? 'Custom roster imported (${c.squad.length} players)!'
                        : 'Invalid JSON format — check field names and try again.';
                  });
                },
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Import Roster'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  c.resetRosterToDefault();
                  _jsonCtrl.text = c.exportRosterJson();
                  setState(() {
                    _status = 'Reset to default fictional roster.';
                  });
                },
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('Reset Default'),
              ),
            ),
          ],
        ),
        if (_status != null) ...[
          const SizedBox(height: 10),
          Text(
            _status!,
            style: const TextStyle(
              color: PitchlineColors.emerald,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ],
      ],
    );
  }
}
