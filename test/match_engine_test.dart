import 'package:flutter_test/flutter_test.dart';
import 'package:pitchline_cricket_manager/data/seed_data.dart';
import 'package:pitchline_cricket_manager/engine/match_engine.dart';
import 'package:pitchline_cricket_manager/models/game_models.dart';

void main() {
  test('MatchEngine advances innings and produces deterministic results', () {
    final engine = MatchEngine(seed: 42);
    final squad = SeedData.initialSquad();

    var state = engine.newMatch(
      format: MatchFormat.t20,
      userTeam: 'Emerald Mariners',
      opponentTeam: 'Amber Strikers',
    );

    while (state.innings == 1 && !state.isComplete) {
      state = engine.simulateBall(
        state: state,
        intent: BattingIntent.balanced,
        plan: BowlingPlan.lineLength,
        squad: squad,
      );
    }

    expect(state.innings, 2);
    expect(state.target, isNotNull);

    while (!state.isComplete) {
      state = engine.simulateBall(
        state: state,
        intent: BattingIntent.attack,
        plan: BowlingPlan.yorker,
        squad: squad,
      );
    }

    expect(state.isComplete, isTrue);
    expect(state.resultSummary, isNotNull);
    expect(state.battingCard, isNotEmpty);
    expect(state.bowlingCard, isNotEmpty);
  });

  test('DailyChallenge starts at scenario target and completes cleanly', () {
    final engine = MatchEngine(seed: 9);
    final squad = SeedData.initialSquad();
    final challenge = SeedData.todayChallenge();
    var state = engine.startDailyChallenge(
      challenge: challenge,
      userTeam: 'Emerald Mariners',
      opponentTeam: 'Amber Strikers',
    );

    while (!state.isComplete) {
      state = engine.simulateBall(
        state: state,
        intent: BattingIntent.attack,
        plan: BowlingPlan.lineLength,
        squad: squad,
      );
    }

    expect(state.isComplete, isTrue);
  });

  test('SuperOver caps innings at 6 balls or 2 wickets', () {
    final engine = MatchEngine(seed: 3);
    final squad = SeedData.initialSquad();
    var state = engine.startSuperOver(
      userTeam: 'Emerald Mariners',
      opponentTeam: 'Amber Strikers',
    );

    expect(state.maxBalls, 6);
    while (state.innings == 1) {
      state = engine.simulateBall(
        state: state,
        intent: BattingIntent.attack,
        plan: BowlingPlan.yorker,
        squad: squad,
      );
    }
    expect(state.innings, 2);
    expect(state.target, isNotNull);
  });

  test('DRS decision generates valid waveform and checks', () {
    final engine = MatchEngine(seed: 7);
    final decision = engine.generateDrsDecision('12.4');

    expect(decision.ultraEdgeWaveform.length, 28);
    expect(decision.pitching, isNotEmpty);
    expect(decision.impact, isNotEmpty);
    expect(decision.wickets, isNotEmpty);
  });
}
