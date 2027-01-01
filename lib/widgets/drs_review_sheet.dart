import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/pitchline_theme.dart';

class DrsReviewSheet extends StatelessWidget {
  final DrsDecision decision;

  const DrsReviewSheet({super.key, required this.decision});

  Color get _verdictColor {
    switch (decision.verdict) {
      case DrsVerdict.out:
        return PitchlineColors.danger;
      case DrsVerdict.notOut:
        return PitchlineColors.emerald;
      case DrsVerdict.umpiresCall:
        return PitchlineColors.gold;
    }
  }

  String get _verdictText {
    switch (decision.verdict) {
      case DrsVerdict.out:
        return 'OUT';
      case DrsVerdict.notOut:
        return 'NOT OUT';
      case DrsVerdict.umpiresCall:
        return "UMPIRE'S CALL";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      decoration: const BoxDecoration(
        color: PitchlineColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: PitchlineColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: PitchlineColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.radar, color: PitchlineColors.cyan, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'DRS REVIEW · Over ${decision.ballLabel} (${decision.appealType})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _verdictColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: _verdictColor),
                ),
                child: Text(
                  _verdictText,
                  style: TextStyle(
                    color: _verdictColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 2D Ball Tracking Pitch Canvas
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 170,
              child: CustomPaint(
                painter: _BallTrackingPainter(
                  decision: decision,
                  verdictColor: _verdictColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Three-check broadcast pills
          Row(
            children: [
              _CheckPill(label: 'PITCHING', value: decision.pitching),
              const SizedBox(width: 8),
              _CheckPill(label: 'IMPACT', value: decision.impact),
              const SizedBox(width: 8),
              _CheckPill(label: 'WICKETS', value: decision.wickets),
            ],
          ),
          const SizedBox(height: 14),
          // UltraEdge waveform canvas
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PitchlineColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PitchlineColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ULTRAEDGE AUDIO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: PitchlineColors.textSecondary,
                      ),
                    ),
                    Text(
                      decision.edgeDetected ? 'SPIKE DETECTED' : 'FLAT LINE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: decision.edgeDetected
                            ? PitchlineColors.danger
                            : PitchlineColors.emerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _UltraEdgePainter(
                      samples: decision.ultraEdgeWaveform,
                      spike: decision.edgeDetected,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            decision.summary,
            style: const TextStyle(
              color: PitchlineColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Return to Match'),
          ),
        ],
      ),
    );
  }
}

class _CheckPill extends StatelessWidget {
  final String label;
  final String value;

  const _CheckPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDanger = value == 'HITTING';
    final isAmber = value == 'MARGINAL' || value == "UMPIRE'S CALL";
    final color = isDanger
        ? PitchlineColors.danger
        : isAmber
            ? PitchlineColors.gold
            : PitchlineColors.emerald;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: PitchlineColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BallTrackingPainter extends CustomPainter {
  final DrsDecision decision;
  final Color verdictColor;

  _BallTrackingPainter({
    required this.decision,
    required this.verdictColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0A241A);
    canvas.drawRect(Offset.zero & size, bg);

    // Pitch strip trapezoid
    final pitchPath = Path()
      ..moveTo(size.width * 0.34, size.height * 0.12)
      ..lineTo(size.width * 0.66, size.height * 0.12)
      ..lineTo(size.width * 0.80, size.height * 0.96)
      ..lineTo(size.width * 0.20, size.height * 0.96)
      ..close();
    canvas.drawPath(pitchPath, Paint()..color = const Color(0xFF2B4636));

    // Stump zone lines
    final corridor = Paint()
      ..color = PitchlineColors.cyan.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(
        size.width * 0.42,
        size.height * 0.12,
        size.width * 0.58,
        size.height * 0.96,
      ),
      corridor,
    );

    // Stumps at far end
    final stumpPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3;
    for (final dx in [-14.0, 0.0, 14.0]) {
      final x = size.width * 0.5 + dx;
      canvas.drawLine(
        Offset(x, size.height * 0.18),
        Offset(x, size.height * 0.34),
        stumpPaint,
      );
    }

    // Ball trajectory path
    final start = Offset(size.width * 0.52, size.height * 0.94);
    final bounce = Offset(
      size.width * (0.5 + decision.pitchX * 0.22),
      size.height * decision.pitchY,
    );
    final target = Offset(
      size.width * (0.5 + decision.stumpImpactX * 0.14),
      size.height * (0.34 - decision.stumpImpactY * 0.16),
    );

    final trackPaint = Paint()
      ..color = verdictColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(bounce.dx, bounce.dy)
      ..lineTo(target.dx, target.dy);
    canvas.drawPath(path, trackPaint);

    // Bounce + predicted impact markers
    canvas.drawCircle(bounce, 5, Paint()..color = PitchlineColors.gold);
    canvas.drawCircle(target, 6.5, Paint()..color = verdictColor);
  }

  @override
  bool shouldRepaint(covariant _BallTrackingPainter oldDelegate) =>
      oldDelegate.decision != decision;
}

class _UltraEdgePainter extends CustomPainter {
  final List<double> samples;
  final bool spike;

  _UltraEdgePainter({required this.samples, required this.spike});

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width, midY),
      Paint()
        ..color = PitchlineColors.border
        ..strokeWidth = 1,
    );

    final path = Path();
    final step = samples.length <= 1 ? size.width : size.width / (samples.length - 1);
    for (int i = 0; i < samples.length; i++) {
      final amp = samples[i] * (size.height * 0.48);
      final y = midY + (i.isEven ? -amp : amp);
      final x = i * step;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = spike ? PitchlineColors.danger : PitchlineColors.cyan
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _UltraEdgePainter oldDelegate) =>
      oldDelegate.samples != samples;
}
