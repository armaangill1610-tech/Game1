import 'dart:math';

import '../models/game_models.dart';

class MatchState {
  final MatchFormat format;
  final String battingTeam;
  final String bowlingTeam;
  final int innings;
  final int? target;
  final int runs;
  final int wickets;
  final int ballsBowled;
  final int maxBallsOverride;
  final bool isComplete;
  final bool isSuperOver;
  final bool isDailyChallenge;
  final List<BallEvent> events;
  final Map<String, BatterLine> battingCard;
  final Map<String, BowlerLine> bowlingCard;
  final int drsReviewsLeft;
  final String? resultSummary;

  const MatchState({
    required this.format,
    required this.battingTeam,
    required this.bowlingTeam,
    required this.innings,
    required this.target,
    required this.runs,
    required this.wickets,
    required this.ballsBowled,
    this.maxBallsOverride = 0,
    required this.isComplete,
    this.isSuperOver = false,
    this.isDailyChallenge = false,
    required this.events,
    this.battingCard = const {},
    this.bowlingCard = const {},
    required this.drsReviewsLeft,
    this.resultSummary,
  });

  int get completedOvers => ballsBowled ~/ 6;
  int get ballsInCurrentOver => ballsBowled % 6;
  int get maxBalls =>
      maxBallsOverride > 0 ? maxBallsOverride : format.totalOvers * 6;
  String get oversText => '$completedOvers.$ballsInCurrentOver';
  double get runRate => ballsBowled == 0 ? 0.0 : (runs * 6.0) / ballsBowled;

  double? get requiredRunRate {
    if (target == null) return null;
    final remainingBalls = maxBalls - ballsBowled;
    if (remainingBalls <= 0) return null;
    return ((target! - runs) * 6.0) / remainingBalls;
  }

  bool get canTriggerSuperOver =>
      isComplete && resultSummary != null && resultSummary!.contains('tied');

  MatchState copyWith({
    String? battingTeam,
    String? bowlingTeam,
    int? innings,
    int? target,
    int? runs,
    int? wickets,
    int? ballsBowled,
    int? maxBallsOverride,
    bool? isComplete,
    bool? isSuperOver,
    bool? isDailyChallenge,
    List<BallEvent>? events,
    Map<String, BatterLine>? battingCard,
    Map<String, BowlerLine>? bowlingCard,
    int? drsReviewsLeft,
    String? resultSummary,
  }) {
    return MatchState(
      format: format,
      battingTeam: battingTeam ?? this.battingTeam,
      bowlingTeam: bowlingTeam ?? this.bowlingTeam,
      innings: innings ?? this.innings,
      target: target ?? this.target,
      runs: runs ?? this.runs,
      wickets: wickets ?? this.wickets,
      ballsBowled: ballsBowled ?? this.ballsBowled,
      maxBallsOverride: maxBallsOverride ?? this.maxBallsOverride,
      isComplete: isComplete ?? this.isComplete,
      isSuperOver: isSuperOver ?? this.isSuperOver,
      isDailyChallenge: isDailyChallenge ?? this.isDailyChallenge,
      events: events ?? this.events,
      battingCard: battingCard ?? this.battingCard,
      bowlingCard: bowlingCard ?? this.bowlingCard,
      drsReviewsLeft: drsReviewsLeft ?? this.drsReviewsLeft,
      resultSummary: resultSummary ?? this.resultSummary,
    );
  }
}

class MatchEngine {
  final Random _rng;

  MatchEngine({int? seed}) : _rng = Random(seed);

  MatchState newMatch({
    required MatchFormat format,
    required String userTeam,
    required String opponentTeam,
  }) {
    return MatchState(
      format: format,
      battingTeam: userTeam,
      bowlingTeam: opponentTeam,
      innings: 1,
      target: null,
      runs: 0,
      wickets: 0,
      ballsBowled: 0,
      isComplete: false,
      events: const [],
      drsReviewsLeft: format == MatchFormat.test ? 3 : 2,
    );
  }

  MatchState startDailyChallenge({
    required DailyChallenge challenge,
    required String userTeam,
    required String opponentTeam,
  }) {
    const totalBalls = 20 * 6;
    final startBalls = totalBalls - (challenge.oversRemaining * 6);
    return MatchState(
      format: MatchFormat.t20,
      battingTeam: userTeam,
      bowlingTeam: opponentTeam,
      innings: 2,
      target: challenge.targetRuns,
      runs: challenge.startRuns,
      wickets: challenge.startWickets,
      ballsBowled: startBalls,
      maxBallsOverride: totalBalls,
      isComplete: false,
      isDailyChallenge: true,
      events: const [],
      drsReviewsLeft: 1,
      resultSummary:
          'DAILY CHALLENGE: Need ${challenge.targetRuns - challenge.startRuns} off ${challenge.oversRemaining * 6} balls!',
    );
  }

  MatchState startSuperOver({
    required String userTeam,
    required String opponentTeam,
  }) {
    return MatchState(
      format: MatchFormat.t20,
      battingTeam: userTeam,
      bowlingTeam: opponentTeam,
      innings: 1,
      target: null,
      runs: 0,
      wickets: 0,
      ballsBowled: 0,
      maxBallsOverride: 6,
      isComplete: false,
      isSuperOver: true,
      events: const [],
      drsReviewsLeft: 1,
      resultSummary: 'SUPER OVER! 6 balls each.',
    );
  }

  MatchState simulateBall({
    required MatchState state,
    required BattingIntent intent,
    required BowlingPlan plan,
    required List<Player> squad,
  }) {
    if (state.isComplete) return state;

    final batters = squad.where((p) => p.role != PlayerRole.bowler).toList();
    final bowlers = squad
        .where((p) =>
            p.role == PlayerRole.bowler || p.role == PlayerRole.allRounder)
        .toList();
    final striker = batters.isNotEmpty
        ? batters[(state.wickets + state.completedOvers) % batters.length].name
        : 'Striker';
    final bowler = bowlers.isNotEmpty
        ? bowlers[state.completedOvers % bowlers.length].name
        : 'Bowler';

    double wicketChance = state.format == MatchFormat.test ? 0.04 : 0.055;
    double boundaryChance = state.format == MatchFormat.test ? 0.11 : 0.14;
    double sixChance = state.format == MatchFormat.test ? 0.02 : 0.05;

    switch (intent) {
      case BattingIntent.defend:
        wicketChance *= 0.65;
        boundaryChance *= 0.6;
        sixChance *= 0.35;
        break;
      case BattingIntent.balanced:
        break;
      case BattingIntent.attack:
        wicketChance *= 1.45;
        boundaryChance *= 1.35;
        sixChance *= 1.5;
        break;
    }

    switch (plan) {
      case BowlingPlan.lineLength:
        wicketChance *= 1.05;
        break;
      case BowlingPlan.yorker:
        boundaryChance *= 0.8;
        wicketChance *= 1.15;
        break;
      case BowlingPlan.shortBall:
        sixChance *= 1.25;
        wicketChance *= 1.1;
        break;
      case BowlingPlan.spinTrap:
        wicketChance *= 1.2;
        sixChance *= 0.9;
        break;
    }

    final roll = _rng.nextDouble();
    final nextBalls = state.ballsBowled + 1;
    final overNo = state.ballsBowled ~/ 6;
    final ballNo = (state.ballsBowled % 6) + 1;

    int runs = 0;
    bool isWicket = false;
    bool isExtra = false;
    String tag = '0';
    String commentary = '';
    DrsDecision? drs;

    if (roll < 0.025) {
      isExtra = true;
      runs = 1;
      tag = 'WD';
      commentary = '$bowler drifts wide outside off. Extra run added.';
    } else if (roll < 0.025 + wicketChance) {
      isWicket = true;
      tag = 'W';
      drs = generateDrsDecision('$overNo.$ballNo');
      commentary = drs.appealType == 'LBW'
          ? 'Big shout for LBW! $striker struck on the pad by $bowler.'
          : 'Appeal behind the stumps! Umpire raises the finger for $striker.';
    } else if (roll < 0.025 + wicketChance + sixChance) {
      runs = 6;
      tag = '6';
      commentary = 'SIX! $striker launches $bowler cleanly over deep mid-wicket.';
    } else if (roll < 0.025 + wicketChance + sixChance + boundaryChance) {
      runs = 4;
      tag = '4';
      commentary = 'FOUR! Crisp timing from $striker racing across the turf.';
    } else if (roll < 0.72) {
      runs = _rng.nextBool() ? 1 : 2;
      tag = '$runs';
      commentary = runs == 1
          ? '$striker taps into the gap for a quick single.'
          : 'Well placed into the deep — they push hard for two.';
    } else {
      runs = 0;
      tag = '0';
      commentary = 'Dot ball. Tight line from $bowler keeps the pressure on.';
    }

    final event = BallEvent(
      overNumber: overNo,
      ballInOver: ballNo,
      runs: runs,
      isWicket: isWicket,
      isExtra: isExtra,
      shortTag: tag,
      commentary: commentary,
      strikerName: striker,
      bowlerName: bowler,
      drsOpportunity: drs,
    );

    final updatedBat = Map<String, BatterLine>.from(state.battingCard);
    if (!isExtra) {
      final prev = updatedBat[striker] ?? BatterLine(name: striker);
      updatedBat[striker] = prev.addBall(runsScored: runs, dismissed: isWicket);
    }

    final updatedBowl = Map<String, BowlerLine>.from(state.bowlingCard);
    final prevBowl = updatedBowl[bowler] ?? BowlerLine(name: bowler);
    updatedBowl[bowler] = prevBowl.addBall(
      runs: runs,
      isWicket: isWicket,
      isExtra: isExtra,
    );

    final newRuns = state.runs + runs;
    final newWickets = state.wickets + (isWicket ? 1 : 0);
    final newEvents = [event, ...state.events].take(140).toList();
    final updatedBalls = isExtra ? state.ballsBowled : nextBalls;

    final maxWkts = state.isSuperOver ? 2 : 10;
    final inningsEnded = updatedBalls >= state.maxBalls || newWickets >= maxWkts;
    final targetChased =
        state.innings == 2 && state.target != null && newRuns >= state.target!;

    if (state.innings == 1 && inningsEnded) {
      return MatchState(
        format: state.format,
        battingTeam: state.bowlingTeam,
        bowlingTeam: state.battingTeam,
        innings: 2,
        target: newRuns + 1,
        runs: 0,
        wickets: 0,
        ballsBowled: 0,
        maxBallsOverride: state.maxBallsOverride,
        isComplete: false,
        isSuperOver: state.isSuperOver,
        events: newEvents,
        battingCard: const {},
        bowlingCard: const {},
        drsReviewsLeft: state.format == MatchFormat.test ? 3 : 2,
        resultSummary:
            '${state.battingTeam} posted $newRuns/$newWickets. Target ${newRuns + 1}.',
      );
    }

    if (state.innings == 2 && (targetChased || inningsEnded)) {
      final summary = targetChased
          ? '${state.battingTeam} won by ${maxWkts - newWickets} wickets!'
          : newRuns == state.target! - 1
              ? 'Match tied! Super Over ready.'
              : '${state.bowlingTeam} won by ${(state.target! - 1) - newRuns} runs!';
      return state.copyWith(
        runs: newRuns,
        wickets: newWickets,
        ballsBowled: updatedBalls,
        isComplete: true,
        events: newEvents,
        battingCard: updatedBat,
        bowlingCard: updatedBowl,
        resultSummary: summary,
      );
    }

    return state.copyWith(
      runs: newRuns,
      wickets: newWickets,
      ballsBowled: updatedBalls,
      events: newEvents,
      battingCard: updatedBat,
      bowlingCard: updatedBowl,
    );
  }

  DrsDecision generateDrsDecision(String ballLabel) {
    final isLbw = _rng.nextBool();
    final pitchX = (_rng.nextDouble() - 0.5) * 0.8;
    final pitchY = 0.58 + _rng.nextDouble() * 0.25;
    final stumpX = (_rng.nextDouble() - 0.5) * 0.72;
    final stumpY = 0.25 + _rng.nextDouble() * 0.72;
    final edgeDetected = !isLbw && _rng.nextDouble() < 0.65;

    final waveform = List<double>.generate(28, (i) {
      final base = _rng.nextDouble() * 0.14;
      if (edgeDetected && (i == 13 || i == 14)) {
        return 0.82 + _rng.nextDouble() * 0.18;
      }
      return base;
    });

    final hittingStumps = stumpX.abs() < 0.28 && stumpY < 0.82;
    final umpiresCall = stumpX.abs() >= 0.28 && stumpX.abs() < 0.4;

    final DrsVerdict verdict;
    final String summary;
    if (isLbw) {
      if (hittingStumps) {
        verdict = DrsVerdict.out;
        summary =
            'Ball tracking shows three reds — original decision stands: OUT.';
      } else if (umpiresCall) {
        verdict = DrsVerdict.umpiresCall;
        summary =
            'Clipping the outside of the bail — Umpire\'s Call, review retained.';
      } else {
        verdict = DrsVerdict.notOut;
        summary = 'Projected missing leg/off stump — overturned to NOT OUT.';
      }
    } else {
      if (edgeDetected) {
        verdict = DrsVerdict.out;
        summary =
            'Clear spike on UltraEdge as the ball passes the bat — OUT.';
      } else {
        verdict = DrsVerdict.notOut;
        summary = 'Flat line on UltraEdge — no bat involved. NOT OUT.';
      }
    }

    return DrsDecision(
      ballLabel: ballLabel,
      appealType: isLbw ? 'LBW' : 'Caught Behind',
      pitching: pitchX.abs() < 0.35 ? 'IN LINE' : 'OUTSIDE OFF',
      impact: pitchX.abs() < 0.3 ? 'IN LINE' : 'MARGINAL',
      wickets: hittingStumps
          ? 'HITTING'
          : umpiresCall
              ? 'UMPIRE\'S CALL'
              : 'MISSING',
      edgeDetected: edgeDetected,
      ultraEdgeWaveform: waveform,
      pitchX: pitchX,
      pitchY: pitchY,
      stumpImpactX: stumpX,
      stumpImpactY: stumpY,
      verdict: verdict,
      summary: summary,
    );
  }
}
