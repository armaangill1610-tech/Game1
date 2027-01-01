import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class AcademyScreen extends StatelessWidget {
  final GameController controller;

  const AcademyScreen({super.key, required this.controller});

  Color _bandColor(String band) {
    switch (band) {
      case 'Wonderkid':
        return PitchlineColors.gold;
      case 'First-XI Ready':
        return PitchlineColors.emerald;
      case 'Late Bloomer':
        return PitchlineColors.cyan;
      default:
        return PitchlineColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: PitchlineColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: PitchlineColors.border),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUTH ACADEMY & SCOUTING',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: PitchlineColors.emerald,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Scout new prospects based on HQ Youth Level',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: PitchlineColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: controller.scoutNewProspect,
                icon: const Icon(Icons.radar, size: 17),
                label: const Text('Scout'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeader(
          title: 'ACADEMY PROSPECTS',
          trailing: '${controller.prospects.length} players',
        ),
        const SizedBox(height: 10),
        ...controller.prospects.map((p) {
          final color = _bandColor(p.assessmentBand);
          final canAfford = controller.clubCashM >= p.promoteFeeM;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PitchlineColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${p.currentOvr}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${p.role.name.toUpperCase()} · Age ${p.age} · Pot ${p.potentialMin}-${p.potentialMax}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: PitchlineColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.assessmentBand.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: canAfford
                      ? () => controller.promoteProspect(p.id)
                      : null,
                  child: Text('Promote\n\$${p.promoteFeeM}M',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),
        SectionHeader(
          title: 'COACHING STAFF',
          trailing: '\$${controller.totalStaffWagesM.toStringAsFixed(1)}M/yr',
        ),
        const SizedBox(height: 10),
        ...controller.staff.map((s) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: s.hired
                    ? PitchlineColors.emerald.withValues(alpha: 0.5)
                    : PitchlineColors.border,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: PitchlineColors.surfaceAlt,
                  child: Text(
                    '${s.rating}★',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: PitchlineColors.gold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      Text(
                        '${s.specialty} Coach · \$${s.annualWageM}M/yr',
                        style: const TextStyle(
                          fontSize: 12,
                          color: PitchlineColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () => controller.toggleStaffContract(s.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: s.hired
                        ? PitchlineColors.danger
                        : PitchlineColors.emerald,
                    side: BorderSide(
                      color: s.hired
                          ? PitchlineColors.danger
                          : PitchlineColors.emerald,
                    ),
                  ),
                  child: Text(s.hired ? 'Release' : 'Hire'),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
