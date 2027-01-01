import 'dart:math';

import '../models/game_models.dart';

class AuctionEngine {
  final Random _rng;
  final List<String> _rivalClubs = const [
    'Amber Strikers',
    'Coastal Royals',
    'Summit United',
    'Harbour Kings',
  ];

  AuctionEngine({int? seed}) : _rng = Random(seed);

  double nextBidIncrement(double currentBidM) =>
      currentBidM < 2.0 ? 0.2 : 0.4;

  ({String bidder, double bidM})? simulateRivalCounterBid({
    required AuctionLot lot,
    required double currentBidM,
  }) {
    final ceiling = (lot.player.overall - 62) * 0.22;
    if (currentBidM >= ceiling) return null;
    if (_rng.nextDouble() > 0.62) return null;
    final rival = _rivalClubs[_rng.nextInt(_rivalClubs.length)];
    final bid = double.parse(
      (currentBidM + nextBidIncrement(currentBidM)).toStringAsFixed(1),
    );
    return (bidder: rival, bidM: bid);
  }
}
