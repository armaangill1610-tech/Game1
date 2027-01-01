import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class HqScreen extends StatelessWidget {
  final GameController controller;

  const HqScreen({super.key, required this.controller});

  IconData _iconFor(String id) {
    switch (id) {
      case 'stadium':
        return Icons.stadium_outlined;
      case 'training':
        return Icons.fitness_center;
      case 'youth':
        return Icons.school_outlined;
      case 'medical':
        return Icons.local_hospital_outlined;
      case 'commercial':
        return Icons.storefront_outlined;
      default:
        return Icons.apartment;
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CLUB HQ CAMPUS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: PitchlineColors.emerald,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Upgrade facilities to unlock long-term edge',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: PitchlineColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Text(
                '\$${controller.clubCashM.toStringAsFixed(1)}M',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: PitchlineColors.gold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'FACILITIES (L1 → L5)'),
        const SizedBox(height: 10),
        ...controller.facilities.map((f) {
          final canAfford = !f.isMaxed && controller.clubCashM >= f.nextUpgradeCostM;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PitchlineColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: PitchlineColors.emerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_iconFor(f.id), color: PitchlineColors.emerald),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${f.category} · Level ${f.level}/${f.maxLevel}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: PitchlineColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: canAfford
                          ? () => controller.upgradeFacility(f.id)
                          : null,
                      child: Text(
                        f.isMaxed ? 'MAX' : '\$${f.nextUpgradeCostM}M',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: List.generate(
                    f.maxLevel,
                    (i) => Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsets.only(right: i == f.maxLevel - 1 ? 0 : 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: i < f.level
                              ? PitchlineColors.emerald
                              : PitchlineColors.surfaceAlt,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  f.effectPerLevel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: PitchlineColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
