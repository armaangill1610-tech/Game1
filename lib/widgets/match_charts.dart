import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/pitchline_theme.dart';

class MatchChartsCard extends StatelessWidget {
  final List<BallEvent> events;

  const MatchChartsCard({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    // Group chronologically by over
    final chronological = events.reversed.toList();
    final Map<int, int> runsByOver = {};
    final Map<int, bool> wicketInOver = {};
    final List<int> cumulativeRuns = [];

    int running = 0;
    for (final e in chronological) {
      running += e.runs;
      cumulativeRuns.add(running);
      runsByOver[e.overNumber] = (runsByOver[e.overNumber] ?? 0) + e.runs;
      if (e.isWicket) wicketInOver[e.overNumber] = true;
    }

    if (runsByOver.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Charts appear once the first ball is bowled.',
            style: TextStyle(color: PitchlineColors.textSecondary),
          ),
        ),
      );
    }

    final sortedOvers = runsByOver.keys.toList()..sort();
    final barData = sortedOvers
        .map((ov) => (
              over: ov + 1,
              runs: runsByOver[ov] ?? 0,
              wicket: wicketInOver[ov] ?? false,
            ))
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MANHATTAN · RUNS PER OVER',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: PitchlineColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 110,
              width: double.infinity,
              child: CustomPaint(
                painter: _ManhattanPainter(bars: barData),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'RUN-RATE WORM',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: PitchlineColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 85,
              width: double.infinity,
              child: CustomPaint(
                painter: _WormPainter(points: cumulativeRuns),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManhattanPainter extends CustomPainter {
  final List<({int over, int runs, bool wicket})> bars;

  _ManhattanPainter({required this.bars});

  @override
  void paint(Canvas canvas, Size size) {
    final maxRuns = max(6, bars.map((b) => b.runs).reduce(max));
    final slotW = size.width / max(1, bars.length);
    final barW = min(22.0, slotW * 0.68);

    // Baseline
    canvas.drawLine(
      Offset(0, size.height - 16),
      Offset(size.width, size.height - 16),
      Paint()
        ..color = PitchlineColors.border
        ..strokeWidth = 1,
    );

    final usableH = size.height - 26;
    for (int i = 0; i < bars.length; i++) {
      final b = bars[i];
      final h = (b.runs / maxRuns) * usableH;
      final left = i * slotW + (slotW - barW) / 2;
      final top = size.height - 16 - h;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barW, max(2, h)),
        const Radius.circular(4),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = b.wicket ? PitchlineColors.danger : PitchlineColors.emerald,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${b.over}',
          style: const TextStyle(
            fontSize: 9,
            color: PitchlineColors.textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(left + (barW - tp.width) / 2, size.height - 13),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ManhattanPainter oldDelegate) =>
      oldDelegate.bars.length != bars.length;
}

class _WormPainter extends CustomPainter {
  final List<int> points;

  _WormPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final maxVal = max(10, points.last);
    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = size.height - ((points[i] / maxVal) * (size.height - 8)) - 4;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = PitchlineColors.cyan
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WormPainter oldDelegate) =>
      oldDelegate.points.length != points.length;
}
