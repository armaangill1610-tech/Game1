import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../theme/pitchline_theme.dart';
import '../widgets/common_widgets.dart';

class AuctionScreen extends StatelessWidget {
  final GameController controller;

  const AuctionScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final lot = controller.currentLot;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            KpiChip(
              label: 'Available Purse',
              value: '\$${controller.clubCashM.toStringAsFixed(1)}M',
              accent: PitchlineColors.gold,
              icon: Icons.account_balance_wallet_outlined,
            ),
            const SizedBox(width: 10),
            KpiChip(
              label: 'Squad Size',
              value: '${controller.squad.length}',
              accent: PitchlineColors.emerald,
              icon: Icons.groups_outlined,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (lot == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: const [
                  Icon(Icons.check_circle_outline,
                      size: 42, color: PitchlineColors.emerald),
                  SizedBox(height: 10),
                  Text(
                    'Auction Complete',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'All featured lots have been processed.',
                    style: TextStyle(color: PitchlineColors.textSecondary),
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: PitchlineColors.surface,
              border: Border.all(
                color: PitchlineColors.gold.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LOT #${controller.currentLotIndex + 1} · ${lot.origin.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: PitchlineColors.gold,
                      ),
                    ),
                    Text(
                      '${lot.player.roleLabel} · OVR ${lot.player.overall}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PitchlineColors.emerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  lot.player.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Age ${lot.player.age} · Bat ${lot.player.batting} · Bowl ${lot.player.bowling} · Field ${lot.player.fielding}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: PitchlineColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: PitchlineColors.bg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CURRENT BID',
                            style: TextStyle(
                              fontSize: 10,
                              color: PitchlineColors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '\$${controller.currentBidM.toStringAsFixed(1)}M',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: PitchlineColors.gold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'HIGHEST BIDDER',
                            style: TextStyle(
                              fontSize: 10,
                              color: PitchlineColors.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            controller.currentLeader,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: PitchlineColors.emerald,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: controller.placeUserBid,
                        icon: const Icon(Icons.gavel),
                        label: const Text('Raise Bid'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.finalizeCurrentLot,
                        child: const Text('Sold / Next'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'SOLD LEDGER'),
        const SizedBox(height: 10),
        if (controller.soldLedger.isEmpty)
          const Text(
            'No completed sales yet.',
            style: TextStyle(color: PitchlineColors.textSecondary),
          )
        else
          ...controller.soldLedger.map(
            (r) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(r.playerName,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(r.teamName,
                  style: const TextStyle(color: PitchlineColors.textSecondary)),
              trailing: Text(
                '\$${r.priceM.toStringAsFixed(1)}M',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: PitchlineColors.gold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
