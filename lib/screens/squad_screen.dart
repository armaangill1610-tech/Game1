import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class SquadScreen extends StatefulWidget {
  final GameController controller;

  const SquadScreen({super.key, required this.controller});

  @override
  State<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends State<SquadScreen> {
  PlayerRole? _filter;

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == null
        ? widget.controller.squad
        : widget.controller.squad.where((p) => p.role == _filter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            FilledButton.icon(
              onPressed: widget.controller.runSquadTraining,
              icon: const Icon(Icons.fitness_center, size: 18),
              label: const Text('Train Squad'),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: widget.controller.runMedicalRecovery,
              icon: const Icon(Icons.healing, size: 18),
              label: const Text('Recover Fitness'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              const SizedBox(width: 8),
              ...PlayerRole.values.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(r.name.toUpperCase()),
                    selected: _filter == r,
                    onSelected: (_) => setState(() => _filter = r),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...filtered.map(
          (p) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PitchlineColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PitchlineColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${p.overall}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: PitchlineColors.emerald,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (p.isCaptain)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Text(
                                    '(C)',
                                    style: TextStyle(
                                      color: PitchlineColors.gold,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              if (p.isKeeper)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Text(
                                    '(WK)',
                                    style: TextStyle(
                                      color: PitchlineColors.cyan,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            '${p.roleLabel} · Age ${p.age} · \$${p.wageMillions}M/yr',
                            style: const TextStyle(
                              fontSize: 12,
                              color: PitchlineColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatMeter(
                        label: 'FORM',
                        value: p.form,
                        color: PitchlineColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatMeter(
                        label: 'FITNESS',
                        value: p.fitness,
                        color: PitchlineColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatMeter(
                        label: 'MORALE',
                        value: p.morale,
                        color: PitchlineColors.gold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
