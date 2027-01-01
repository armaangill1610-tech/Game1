import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/drs_review_sheet.dart';
import '../widgets/match_charts.dart';

class MatchScreen extends StatefulWidget {
  final GameController controller;

  const MatchScreen({super.key, required this.controller});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  int _detailTab = 0; // 0 = Commentary, 1 = Scorecard, 2 = Charts

  void _openDrs(BuildContext context, DrsDecision decision) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DrsReviewSheet(decision: decision),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final m = controller.match;
    final recentBalls = m.events.take(6).toList().reversed.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Scoreboard Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF102A3A), Color(0xFF0E1D2D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: PitchlineColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    m.isSuperOver
                        ? 'SUPER OVER'
                        : m.isDailyChallenge
                            ? 'DAILY CHALLENGE · T20'
                            : 'INNINGS ${m.innings} · ${m.format.label}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: PitchlineColors.cyan,
                    ),
                  ),
                  Text(
                    'DRS LEFT: ${m.drsReviewsLeft}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: PitchlineColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      m.battingTeam,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${m.runs}/${m.wickets}',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: PitchlineColors.emerald,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${m.oversText})',
                    style: const TextStyle(
                      fontSize: 15,
                      color: PitchlineColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CRR: ${m.runRate.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: PitchlineColors.textSecondary,
                    ),
                  ),
                  if (m.target != null)
                    Text(
                      'Target ${m.target} · RRR ${m.requiredRunRate?.toStringAsFixed(2) ?? '-'}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PitchlineColors.gold,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      children: MatchFormat.values.map((fmt) {
                        return ChoiceChip(
                          label: Text(fmt.label,
                              style: const TextStyle(fontSize: 10)),
                          selected: m.format == fmt,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) =>
                              controller.startNewMatch(format: fmt),
                        );
                      }).toList(),
                    ),
                ],
              ),
              if (m.resultSummary != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: PitchlineColors.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.resultSummary!,
                          style: const TextStyle(
                            color: PitchlineColors.gold,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (m.canTriggerSuperOver)
                        FilledButton(
                          onPressed: controller.launchSuperOver,
                          child: const Text('Super Over'),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'RECENT:',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: PitchlineColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...recentBalls.map((e) {
                    final color = e.isWicket
                        ? PitchlineColors.danger
                        : e.runs >= 4
                            ? PitchlineColors.emerald
                            : e.isExtra
                                ? PitchlineColors.gold
                                : PitchlineColors.surfaceAlt;
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        e.shortTag,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Core Playback Controls
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: m.isComplete
                            ? () => controller.startNewMatch(format: m.format)
                            : controller.toggleAutoPlay,
                        icon: Icon(
                          m.isComplete
                              ? Icons.replay
                              : controller.isAutoPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                        ),
                        label: Text(
                          m.isComplete
                              ? 'New Match'
                              : controller.isAutoPlaying
                                  ? 'Pause'
                                  : 'Auto Play',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: m.isComplete
                            ? null
                            : controller.cyclePlaybackSpeed,
                        child: Text('${controller.playbackSpeed}x'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: m.isComplete
                            ? null
                            : () => _openDrs(
                                context, controller.triggerManualDrs()),
                        child: const Text('DRS'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed:
                            m.isComplete ? null : controller.stepNextBall,
                        icon: const Icon(Icons.skip_next, size: 18),
                        label: const Text('Next Ball'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed:
                            m.isComplete ? null : controller.simulateOver,
                        icon: const Icon(Icons.fast_forward, size: 18),
                        label: const Text('Sim Over'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed:
                            m.isComplete ? null : controller.simulateInnings,
                        icon: const Icon(Icons.bolt, size: 18),
                        label: const Text('Sim Inns'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Live Tactics Selector
        const SectionHeader(title: 'LIVE TACTICS'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BattingIntent.values.map((intent) {
            final selected = controller.battingIntent == intent;
            return ChoiceChip(
              label: Text('Bat: ${intent.name.toUpperCase()}'),
              selected: selected,
              onSelected: (_) => controller.setBattingIntent(intent),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BowlingPlan.values.map((plan) {
            final selected = controller.bowlingPlan == plan;
            return ChoiceChip(
              label: Text('Bowl: ${plan.name.toUpperCase()}'),
              selected: selected,
              onSelected: (_) => controller.setBowlingPlan(plan),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        // Commentary / Scorecard / Charts toggle
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Live')),
                selected: _detailTab == 0,
                onSelected: (_) => setState(() => _detailTab = 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Scorecard')),
                selected: _detailTab == 1,
                onSelected: (_) => setState(() => _detailTab = 1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Charts')),
                selected: _detailTab == 2,
                onSelected: (_) => setState(() => _detailTab = 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_detailTab == 2) ...[
          MatchChartsCard(events: m.events),
        ] else if (_detailTab == 1) ...[
          const SectionHeader(title: 'BATTING CARD'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: m.battingCard.values.isEmpty
                  ? const [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No batting stats recorded yet.',
                            style: TextStyle(
                                color: PitchlineColors.textSecondary)),
                      )
                    ]
                  : m.battingCard.values
                      .map((b) => ListTile(
                            dense: true,
                            title: Text('${b.name}${b.out ? '' : '*'}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text('4s: ${b.fours} · 6s: ${b.sixes}'),
                            trailing: Text(
                              '${b.runs} (${b.balls}) · SR ${b.strikeRate.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: PitchlineColors.emerald,
                              ),
                            ),
                          ))
                      .toList(),
            ),
          ),
          const SizedBox(height: 14),
          const SectionHeader(title: 'BOWLING CARD'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: m.bowlingCard.values.isEmpty
                  ? const [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No bowling stats recorded yet.',
                            style: TextStyle(
                                color: PitchlineColors.textSecondary)),
                      )
                    ]
                  : m.bowlingCard.values
                      .map((bw) => ListTile(
                            dense: true,
                            title: Text(bw.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text('Overs: ${bw.oversText}'),
                            trailing: Text(
                              '${bw.wickets}/${bw.runsConceded} · Econ ${bw.economy.toStringAsFixed(1)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: PitchlineColors.cyan,
                              ),
                            ),
                          ))
                      .toList(),
            ),
          ),
        ] else if (m.events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Press Auto Play or Next Ball to begin live simulation.',
                style: TextStyle(color: PitchlineColors.textSecondary),
              ),
            ),
          )
        else
          ...m.events.take(25).map(
                (event) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PitchlineColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: event.isWicket
                          ? PitchlineColors.danger.withValues(alpha: 0.6)
                          : PitchlineColors.border,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(
                          event.overLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: PitchlineColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.commentary,
                              style: const TextStyle(fontSize: 13, height: 1.35),
                            ),
                            if (event.drsOpportunity != null) ...[
                              const SizedBox(height: 6),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () =>
                                    _openDrs(context, event.drsOpportunity!),
                                icon: const Icon(Icons.radar, size: 15),
                                label: const Text('Inspect DRS Replay'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ],
    );
  }
}
