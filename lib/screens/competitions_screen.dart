import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class CompetitionsScreen extends StatelessWidget {
  final GameController controller;
  final ValueChanged<MatchFormat> onStartTournamentMatch;

  const CompetitionsScreen({
    super.key,
    required this.controller,
    required this.onStartTournamentMatch,
  });

  @override
  Widget build(BuildContext context) {
    final comps = [
      (
        title: 'Meridian T20 Cup',
        format: MatchFormat.t20,
        teams: '6 Clubs · Top 4 Playoffs',
        prize: '\$6.5M',
        accent: PitchlineColors.emerald,
        icon: Icons.bolt,
      ),
      (
        title: 'Harbour 50-Over Trophy',
        format: MatchFormat.odi,
        teams: '6 Clubs · Round Robin + Final',
        prize: '\$8.0M',
        accent: PitchlineColors.cyan,
        icon: Icons.emoji_events_outlined,
      ),
      (
        title: 'Red-Ball Championship',
        format: MatchFormat.test,
        teams: '4 Divisions · 90-Over Days',
        prize: '\$10.0M',
        accent: PitchlineColors.gold,
        icon: Icons.workspace_premium_outlined,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionHeader(title: 'TOURNAMENTS & LEAGUES'),
        const SizedBox(height: 10),
        ...comps.map(
          (c) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.accent.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(c.icon, color: c.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${c.teams} · Prize ${c.prize}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: PitchlineColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => onStartTournamentMatch(c.format),
                  child: const Text('Play'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const SectionHeader(title: 'PLAYOFF BRACKET (PROJECTED)'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _BracketRow(
                  stage: 'SEMI-FINAL 1',
                  matchup:
                      '${controller.standings[0].teamName} vs ${controller.standings[3].teamName}',
                ),
                const Divider(height: 20, color: PitchlineColors.border),
                _BracketRow(
                  stage: 'SEMI-FINAL 2',
                  matchup:
                      '${controller.standings[1].teamName} vs ${controller.standings[2].teamName}',
                ),
                const Divider(height: 20, color: PitchlineColors.border),
                const _BracketRow(
                  stage: 'GRAND FINAL',
                  matchup: 'Harbour Stadium · Under Lights',
                  highlight: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'SPONSOR OFFERS'),
        const SizedBox(height: 10),
        ...controller.availableSponsors.map((sp) {
          final selected = controller.activeSponsor == sp.name;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? PitchlineColors.gold
                    : PitchlineColors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sp.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${sp.perk} · +\$${sp.bonusM.toStringAsFixed(1)}M/yr',
                        style: const TextStyle(
                          fontSize: 12,
                          color: PitchlineColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: selected
                      ? null
                      : () => controller.selectSponsor(sp.name),
                  child: Text(selected ? 'Active' : 'Sign'),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _BracketRow extends StatelessWidget {
  final String stage;
  final String matchup;
  final bool highlight;

  const _BracketRow({
    required this.stage,
    required this.matchup,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 92,
          child: Text(
            stage,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: highlight
                  ? PitchlineColors.gold
                  : PitchlineColors.emerald,
            ),
          ),
        ),
        Expanded(
          child: Text(
            matchup,
            style: TextStyle(
              fontSize: 13,
              fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
