import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/game_models.dart';
import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class HomeHubScreen extends StatelessWidget {
  final GameController controller;
  final ValueChanged<int> onNavigate;

  const HomeHubScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  void _showCareerModal(BuildContext context) {
    final textCtrl = TextEditingController(text: controller.clubName);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: PitchlineColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 18, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'CAREER MODE & SAVE SLOTS',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: [0, 1, 2].map((slot) {
                final active = controller.activeSlot == slot;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: slot == 2 ? 0 : 8),
                    child: OutlinedButton(
                      onPressed: () {
                        controller.selectSaveSlot(slot);
                        Navigator.of(ctx).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: active
                            ? PitchlineColors.emerald.withValues(alpha: 0.16)
                            : null,
                        side: BorderSide(
                          color: active
                              ? PitchlineColors.emerald
                              : PitchlineColors.border,
                        ),
                      ),
                      child: Text('Slot ${slot + 1}'),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: textCtrl,
              decoration: const InputDecoration(
                labelText: 'Club / Team Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CareerMode.values.map((mode) {
                return ActionChip(
                  label: Text(mode.label),
                  onPressed: () {
                    controller.switchCareerMode(
                      mode,
                      customClubName: textCtrl.text,
                    );
                    Navigator.of(ctx).pop();
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = controller.match;
    final daily = controller.dailyChallenge;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Next fixture / live match hero card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF0E332A), Color(0xFF0F2031)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: PitchlineColors.emerald.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => _showCareerModal(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: PitchlineColors.emerald.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${controller.careerMode.label.toUpperCase()} · S${controller.seasonNumber} · SLOT ${controller.activeSlot + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: PitchlineColors.emerald,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    m.isComplete
                        ? 'FINAL'
                        : m.ballsBowled == 0
                            ? 'MATCHDAY'
                            : 'LIVE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: m.isComplete
                          ? PitchlineColors.gold
                          : PitchlineColors.cyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${controller.clubName} vs ${SeedData.opponentClubName}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: PitchlineColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                m.ballsBowled == 0 && !m.isComplete
                    ? '${m.format.label} Fixture · Harbour Stadium · Evening Deck'
                    : '${m.battingTeam}: ${m.runs}/${m.wickets} (${m.oversText} ov) · CRR ${m.runRate.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: PitchlineColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onNavigate(1),
                      icon: Icon(
                        m.ballsBowled == 0
                            ? Icons.play_arrow
                            : Icons.sports_cricket,
                        size: 18,
                      ),
                      label: Text(
                        m.ballsBowled == 0 ? 'Play Match' : 'Resume Match',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => _showCareerModal(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PitchlineColors.textPrimary,
                      side: const BorderSide(color: PitchlineColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.switch_account_outlined, size: 18),
                    label: const Text('Career'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Daily Challenge card
        InkWell(
          onTap: () {
            controller.launchDailyChallenge();
            onNavigate(1);
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PitchlineColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: PitchlineColors.gold.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department,
                    color: PitchlineColors.gold, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DAILY CHALLENGE · ${daily.title.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: PitchlineColors.gold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        daily.scenario,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: PitchlineColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: PitchlineColors.gold),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            KpiChip(
              label: 'Club Cash',
              value: '\$${controller.clubCashM.toStringAsFixed(1)}M',
              accent: PitchlineColors.gold,
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(width: 10),
            KpiChip(
              label: 'Trophies',
              value: '${controller.trophies.length}',
              accent: PitchlineColors.emerald,
              icon: Icons.emoji_events_outlined,
            ),
            const SizedBox(width: 10),
            KpiChip(
              label: 'Squad OVR',
              value: controller.squadAverageRating.toStringAsFixed(0),
              accent: PitchlineColors.cyan,
              icon: Icons.analytics_outlined,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'QUICK ACTIONS'),
        const SizedBox(height: 10),
        Row(
          children: [
            _ActionTile(
              icon: Icons.fitness_center,
              label: 'Train XI',
              color: PitchlineColors.emerald,
              onTap: () {
                controller.runSquadTraining();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Training drill complete — squad form boosted.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            _ActionTile(
              icon: Icons.school_outlined,
              label: 'Academy',
              color: PitchlineColors.cyan,
              onTap: () => onNavigate(6),
            ),
            const SizedBox(width: 8),
            _ActionTile(
              icon: Icons.gavel_outlined,
              label: 'Auction',
              color: PitchlineColors.gold,
              onTap: () => onNavigate(4),
            ),
            const SizedBox(width: 8),
            _ActionTile(
              icon: Icons.apartment_outlined,
              label: 'Club HQ',
              color: PitchlineColors.textPrimary,
              onTap: () => onNavigate(3),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const SectionHeader(title: 'CLUB INBOX', trailing: 'Latest'),
        const SizedBox(height: 10),
        ...controller.news.take(4).map(
              (item) => Container(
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.tag,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: PitchlineColors.emerald,
                          ),
                        ),
                        Text(
                          item.timestamp,
                          style: const TextStyle(
                            fontSize: 11,
                            color: PitchlineColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: PitchlineColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PitchlineColors.textSecondary,
                        height: 1.35,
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

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: PitchlineColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PitchlineColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: PitchlineColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
