import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class FinancesScreen extends StatelessWidget {
  final GameController controller;

  const FinancesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final totalIncome =
        controller.projectedTicketRevenueM + controller.projectedSponsorRevenueM;
    final net = totalIncome - controller.totalWagesM;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SectionHeader(
          title: 'SEASON ${controller.seasonNumber} BUDGET',
          trailing: '\$${controller.clubCashM.toStringAsFixed(1)}M cash',
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _RowLine(
                  label: 'Ticket Revenue (Projected)',
                  value:
                      '+\$${controller.projectedTicketRevenueM.toStringAsFixed(1)}M',
                  color: PitchlineColors.emerald,
                ),
                const SizedBox(height: 8),
                _RowLine(
                  label: 'Sponsor Income (Projected)',
                  value:
                      '+\$${controller.projectedSponsorRevenueM.toStringAsFixed(1)}M',
                  color: PitchlineColors.emerald,
                ),
                const SizedBox(height: 8),
                _RowLine(
                  label: 'Player Wages',
                  value:
                      '-\$${controller.totalPlayerWagesM.toStringAsFixed(1)}M',
                  color: PitchlineColors.danger,
                ),
                const SizedBox(height: 8),
                _RowLine(
                  label: 'Coaching Staff Wages',
                  value: '-\$${controller.totalStaffWagesM.toStringAsFixed(1)}M',
                  color: PitchlineColors.danger,
                ),
                const Divider(height: 22, color: PitchlineColors.border),
                _RowLine(
                  label: 'Projected Net Balance',
                  value: '${net >= 0 ? '+' : ''}\$${net.toStringAsFixed(1)}M',
                  color: net >= 0 ? PitchlineColors.gold : PitchlineColors.danger,
                  bold: true,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      controller.advanceSeason();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Season ${controller.seasonNumber} started!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.emoji_events_outlined),
                    label: const Text('Complete & Advance Season'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        SectionHeader(
          title: 'TROPHY CABINET',
          trailing: '${controller.trophies.length} won',
        ),
        const SizedBox(height: 10),
        if (controller.trophies.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Complete a season to lift your first trophy.',
                style: TextStyle(color: PitchlineColors.textSecondary),
              ),
            ),
          )
        else
          ...controller.trophies.map(
            (t) => Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events,
                    color: PitchlineColors.gold),
                title: Text(t.title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('Season ${t.season} · ${t.format}'),
              ),
            ),
          ),
        const SizedBox(height: 22),
        const SectionHeader(title: 'LEAGUE STANDINGS'),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    SizedBox(width: 24, child: Text('#', style: _hdrStyle)),
                    Expanded(child: Text('TEAM', style: _hdrStyle)),
                    SizedBox(
                        width: 30,
                        child: Text('P',
                            textAlign: TextAlign.center, style: _hdrStyle)),
                    SizedBox(
                        width: 30,
                        child: Text('W',
                            textAlign: TextAlign.center, style: _hdrStyle)),
                    SizedBox(
                        width: 48,
                        child: Text('NRR',
                            textAlign: TextAlign.right, style: _hdrStyle)),
                    SizedBox(
                        width: 38,
                        child: Text('PTS',
                            textAlign: TextAlign.right, style: _hdrStyle)),
                  ],
                ),
              ),
              const Divider(height: 1, color: PitchlineColors.border),
              ...controller.standings.asMap().entries.map((entry) {
                final idx = entry.key;
                final s = entry.value;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  color: s.isUserTeam
                      ? PitchlineColors.emerald.withValues(alpha: 0.08)
                      : Colors.transparent,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: PitchlineColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          s.teamName,
                          style: TextStyle(
                            fontWeight: s.isUserTeam
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: s.isUserTeam
                                ? PitchlineColors.emerald
                                : PitchlineColors.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(
                          width: 30,
                          child:
                              Text('${s.played}', textAlign: TextAlign.center)),
                      SizedBox(
                          width: 30,
                          child: Text('${s.won}', textAlign: TextAlign.center)),
                      SizedBox(
                        width: 48,
                        child: Text(
                          s.nrr >= 0
                              ? '+${s.nrr.toStringAsFixed(2)}'
                              : s.nrr.toStringAsFixed(2),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 12,
                              color: PitchlineColors.textSecondary),
                        ),
                      ),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${s.points}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

const _hdrStyle = TextStyle(
  fontSize: 10.5,
  fontWeight: FontWeight.w800,
  color: PitchlineColors.textSecondary,
);

class _RowLine extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool bold;

  const _RowLine({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: bold
                ? PitchlineColors.textPrimary
                : PitchlineColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: color,
            fontSize: bold ? 16 : 13.5,
          ),
        ),
      ],
    );
  }
}
