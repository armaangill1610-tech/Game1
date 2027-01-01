import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../engine/auction_engine.dart';
import '../engine/match_engine.dart';
import '../models/game_models.dart';
import '../theme/pitchline_theme.dart';

class GameController extends ChangeNotifier {
  static String _slotKey(int slot) => 'pitchline.save.slot.$slot.v2';

  final MatchEngine _matchEngine = MatchEngine();
  final AuctionEngine _auctionEngine = AuctionEngine();
  final Random _rng = Random();

  int activeSlot = 0;
  CareerMode careerMode = CareerMode.club;
  AppThemeStyle themeStyle = AppThemeStyle.emeraldNight;
  String clubName = SeedData.userClubName;
  String activeSponsor = 'Apex Kits';

  final List<({String name, String perk, double bonusM})> availableSponsors =
      const [
    (name: 'Apex Kits', perk: 'Guaranteed annual payout', bonusM: 1.5),
    (name: 'Harbour Energy', perk: 'High matchday bonus', bonusM: 2.4),
    (name: 'Aurora Air', perk: 'Champions trophy bonus', bonusM: 3.1),
  ];

  List<Player> squad = SeedData.initialSquad();
  List<AcademyProspect> prospects = SeedData.initialProspects();
  List<StaffMember> staff = SeedData.initialStaff();
  List<Facility> facilities = SeedData.initialFacilities();
  List<LeagueStanding> standings = SeedData.initialStandings();
  List<TrophyRecord> trophies = [];
  List<NewsItem> news = SeedData.initialNews();

  double clubCashM = 18.4;
  int boardConfidence = 84;
  int seasonNumber = 1;

  // Match playback state
  late MatchState match;
  BattingIntent battingIntent = BattingIntent.balanced;
  BowlingPlan bowlingPlan = BowlingPlan.lineLength;
  bool isAutoPlaying = false;
  int playbackSpeed = 1;
  Timer? _autoTimer;

  // Auction state
  final List<AuctionLot> _auctionLots = SeedData.initialAuctionLots();
  int currentLotIndex = 0;
  double currentBidM = 1.5;
  String currentLeader = 'Opening Bid';
  final List<AuctionRecord> soldLedger = [];

  GameController() {
    match = _matchEngine.newMatch(
      format: MatchFormat.t20,
      userTeam: clubName,
      opponentTeam: SeedData.opponentClubName,
    );
    currentBidM = _auctionLots.first.basePriceM;
    _loadSlot(activeSlot);
  }

  AuctionLot? get currentLot => currentLotIndex < _auctionLots.length
      ? _auctionLots[currentLotIndex]
      : null;

  double get totalPlayerWagesM =>
      squad.fold(0.0, (sum, p) => sum + p.wageMillions);

  double get totalStaffWagesM =>
      staff.where((s) => s.hired).fold(0.0, (sum, s) => sum + s.annualWageM);

  double get totalWagesM => totalPlayerWagesM + totalStaffWagesM;

  double get projectedTicketRevenueM =>
      3.8 + facilities.firstWhere((f) => f.id == 'stadium').level * 1.1;

  double get projectedSponsorRevenueM {
    final sponsorBonus = availableSponsors
        .firstWhere((s) => s.name == activeSponsor,
            orElse: () => availableSponsors.first)
        .bonusM;
    return 4.2 +
        sponsorBonus +
        facilities.firstWhere((f) => f.id == 'commercial').level * 1.3;
  }

  double get squadAverageRating => squad.isEmpty
      ? 0
      : squad.map((p) => p.overall).reduce((a, b) => a + b) / squad.length;

  DailyChallenge get dailyChallenge => SeedData.todayChallenge();

  void setThemeStyle(AppThemeStyle style) {
    themeStyle = style;
    notifyListeners();
  }

  void selectSponsor(String name) {
    activeSponsor = name;
    HapticFeedback.lightImpact();
    news = [
      NewsItem(
        title: 'New Sponsor Signed: $name',
        body: 'Updated seasonal revenue projection in Finances.',
        tag: 'FINANCE',
        timestamp: 'Just now',
      ),
      ...news,
    ];
    _saveSlot(activeSlot);
    notifyListeners();
  }

  String exportRosterJson() {
    return const JsonEncoder.withIndent('  ')
        .convert(squad.map((p) => p.toJson()).toList());
  }

  bool importRosterJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List || decoded.isEmpty) return false;
      final parsed = decoded
          .map((e) => Player.fromJson(e as Map<String, dynamic>))
          .toList();
      squad = parsed;
      _saveSlot(activeSlot);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void resetRosterToDefault() {
    squad = SeedData.initialSquad();
    _saveSlot(activeSlot);
    notifyListeners();
  }

  void switchCareerMode(CareerMode mode, {String? customClubName}) {
    careerMode = mode;
    if (customClubName != null && customClubName.trim().isNotEmpty) {
      clubName = customClubName.trim();
    } else if (mode == CareerMode.national) {
      clubName = SeedData.nationalTeams.first;
    } else {
      clubName = SeedData.userClubName;
    }
    news = [
      NewsItem(
        title: 'Career Mode Updated: ${mode.label}',
        body: 'Now managing $clubName.',
        tag: 'CAREER',
        timestamp: 'Just now',
      ),
      ...news,
    ];
    _saveSlot(activeSlot);
    notifyListeners();
  }

  Future<void> selectSaveSlot(int slot) async {
    pauseAutoPlay();
    await _saveSlot(activeSlot);
    activeSlot = slot;
    await _loadSlot(slot);
    notifyListeners();
  }

  void setBattingIntent(BattingIntent intent) {
    battingIntent = intent;
    notifyListeners();
  }

  void setBowlingPlan(BowlingPlan plan) {
    bowlingPlan = plan;
    notifyListeners();
  }

  void toggleAutoPlay() {
    if (isAutoPlaying) {
      pauseAutoPlay();
    } else {
      startAutoPlay();
    }
  }

  void startAutoPlay() {
    if (match.isComplete) return;
    isAutoPlaying = true;
    _autoTimer?.cancel();
    final ms = playbackSpeed == 4
        ? 260
        : playbackSpeed == 2
            ? 520
            : 1000;
    _autoTimer = Timer.periodic(Duration(milliseconds: ms), (_) {
      stepNextBall();
      if (match.isComplete) {
        pauseAutoPlay();
      }
    });
    notifyListeners();
  }

  void pauseAutoPlay() {
    isAutoPlaying = false;
    _autoTimer?.cancel();
    _autoTimer = null;
    notifyListeners();
  }

  void cyclePlaybackSpeed() {
    playbackSpeed = playbackSpeed == 1
        ? 2
        : playbackSpeed == 2
            ? 4
            : 1;
    if (isAutoPlaying) {
      startAutoPlay();
    } else {
      notifyListeners();
    }
  }

  void stepNextBall() {
    match = _matchEngine.simulateBall(
      state: match,
      intent: battingIntent,
      plan: bowlingPlan,
      squad: squad,
    );
    if (match.events.isNotEmpty) {
      final latest = match.events.first;
      if (latest.isWicket) {
        HapticFeedback.heavyImpact();
      } else if (latest.runs >= 4) {
        HapticFeedback.mediumImpact();
      }
    }
    notifyListeners();
  }

  void simulateOver() {
    final targetBalls = match.ballsBowled + (6 - match.ballsInCurrentOver);
    final startInnings = match.innings;
    while (!match.isComplete &&
        match.innings == startInnings &&
        match.ballsBowled < targetBalls) {
      stepNextBall();
    }
  }

  void simulateInnings() {
    pauseAutoPlay();
    final startInnings = match.innings;
    while (!match.isComplete && match.innings == startInnings) {
      stepNextBall();
    }
  }

  void startNewMatch({MatchFormat format = MatchFormat.t20}) {
    pauseAutoPlay();
    match = _matchEngine.newMatch(
      format: format,
      userTeam: clubName,
      opponentTeam: SeedData.opponentClubName,
    );
    notifyListeners();
  }

  void launchDailyChallenge() {
    pauseAutoPlay();
    match = _matchEngine.startDailyChallenge(
      challenge: dailyChallenge,
      userTeam: clubName,
      opponentTeam: SeedData.opponentClubName,
    );
    notifyListeners();
  }

  void launchSuperOver() {
    pauseAutoPlay();
    match = _matchEngine.startSuperOver(
      userTeam: clubName,
      opponentTeam: SeedData.opponentClubName,
    );
    notifyListeners();
  }

  DrsDecision triggerManualDrs() {
    HapticFeedback.mediumImpact();
    if (match.drsReviewsLeft > 0) {
      match = match.copyWith(drsReviewsLeft: match.drsReviewsLeft - 1);
      notifyListeners();
    }
    return _matchEngine.generateDrsDecision(match.oversText);
  }

  bool upgradeFacility(String facilityId) {
    final idx = facilities.indexWhere((f) => f.id == facilityId);
    if (idx == -1) return false;
    final facility = facilities[idx];
    if (facility.isMaxed || clubCashM < facility.nextUpgradeCostM) {
      return false;
    }
    clubCashM = double.parse(
        (clubCashM - facility.nextUpgradeCostM).toStringAsFixed(1));
    facilities = List.from(facilities)
      ..[idx] = facility.copyWith(level: facility.level + 1);
    boardConfidence = (boardConfidence + 2).clamp(0, 100);
    HapticFeedback.lightImpact();
    news = [
      NewsItem(
        title: '${facility.name} Upgraded to L${facility.level + 1}',
        body: 'New capability unlocked: ${facility.effectPerLevel}.',
        tag: 'HQ',
        timestamp: 'Just now',
      ),
      ...news,
    ];
    _saveSlot(activeSlot);
    notifyListeners();
    return true;
  }

  void toggleStaffContract(String staffId) {
    final idx = staff.indexWhere((s) => s.id == staffId);
    if (idx == -1) return;
    final member = staff[idx];
    staff = List.from(staff)..[idx] = member.copyWith(hired: !member.hired);
    HapticFeedback.lightImpact();
    _saveSlot(activeSlot);
    notifyListeners();
  }

  void scoutNewProspect() {
    final youthLevel = facilities.firstWhere((f) => f.id == 'youth').level;
    final firstNames = ['Aryan', 'Ben', 'Zaid', 'Ethan', 'Vivaan', 'Liam', 'Omar'];
    final lastNames = ['Verma', 'Clarke', 'Khan', 'Bhat', 'Morris', 'Sharma', 'Roy'];
    final roles = PlayerRole.values;
    final role = roles[_rng.nextInt(roles.length)];
    final baseOvr = 58 + youthLevel * 3 + _rng.nextInt(8);
    final potMin = baseOvr + 10;
    final potMax = potMin + 8 + _rng.nextInt(6);
    final band = potMax >= 88
        ? 'Wonderkid'
        : baseOvr >= 67
            ? 'First-XI Ready'
            : _rng.nextBool()
                ? 'Late Bloomer'
                : 'Prospect';

    final p = AcademyProspect(
      id: 'ac_${DateTime.now().millisecondsSinceEpoch}',
      name:
          '${firstNames[_rng.nextInt(firstNames.length)]} ${lastNames[_rng.nextInt(lastNames.length)]}',
      role: role,
      age: 17 + _rng.nextInt(4),
      currentOvr: baseOvr,
      potentialMin: potMin,
      potentialMax: potMax,
      assessmentBand: band,
      promoteFeeM: double.parse((0.4 + (baseOvr - 58) * 0.05).toStringAsFixed(1)),
    );
    prospects = [p, ...prospects];
    HapticFeedback.lightImpact();
    _saveSlot(activeSlot);
    notifyListeners();
  }

  bool promoteProspect(String prospectId) {
    final idx = prospects.indexWhere((p) => p.id == prospectId);
    if (idx == -1) return false;
    final prospect = prospects[idx];
    if (clubCashM < prospect.promoteFeeM) return false;
    clubCashM =
        double.parse((clubCashM - prospect.promoteFeeM).toStringAsFixed(1));
    squad = [...squad, prospect.toSeniorPlayer()];
    prospects = List.from(prospects)..removeAt(idx);
    news = [
      NewsItem(
        title: '${prospect.name} Promoted to Senior XI',
        body: 'Academy graduate (${prospect.assessmentBand}) joined the squad.',
        tag: 'ACADEMY',
        timestamp: 'Just now',
      ),
      ...news,
    ];
    HapticFeedback.mediumImpact();
    _saveSlot(activeSlot);
    notifyListeners();
    return true;
  }

  void runSquadTraining() {
    final trainingLevel =
        facilities.firstWhere((f) => f.id == 'training').level;
    final hasBatCoach = staff.any((s) => s.hired && s.specialty == 'Batting');
    final gain = (trainingLevel >= 4 ? 2 : 1) + (hasBatCoach ? 1 : 0);
    squad = squad
        .map((p) => p.copyWith(
              form: (p.form + gain).clamp(0, 100),
              fitness: (p.fitness - 3).clamp(40, 100),
              morale: (p.morale + 1).clamp(0, 100),
            ))
        .toList();
    news = [
      NewsItem(
        title: 'Squad Session Complete',
        body:
            'Form boosted across the XI (+$gain) using Level $trainingLevel Training Centre.',
        tag: 'TRAINING',
        timestamp: 'Just now',
      ),
      ...news,
    ];
    _saveSlot(activeSlot);
    notifyListeners();
  }

  void runMedicalRecovery() {
    final medLevel = facilities.firstWhere((f) => f.id == 'medical').level;
    final hasPhysio = staff.any((s) => s.hired && s.specialty == 'Physio');
    final boost = 5 + medLevel * 2 + (hasPhysio ? 4 : 0);
    squad = squad
        .map((p) => p.copyWith(fitness: (p.fitness + boost).clamp(0, 100)))
        .toList();
    _saveSlot(activeSlot);
    notifyListeners();
  }

  void advanceSeason() {
    final net =
        projectedTicketRevenueM + projectedSponsorRevenueM - totalWagesM;
    clubCashM = double.parse((clubCashM + net).toStringAsFixed(1));
    trophies = [
      TrophyRecord(
        season: seasonNumber,
        title: '${SeedData.leagueName} Champions',
        format: 'T20',
      ),
      ...trophies,
    ];
    squad = squad
        .map((p) => p.copyWith(
              age: p.age + 1,
              fitness: 92,
              morale: (p.morale + 4).clamp(0, 100),
            ))
        .toList();
    seasonNumber += 1;
    boardConfidence = (boardConfidence + 6).clamp(0, 100);
    news = [
      NewsItem(
        title: 'Season $seasonNumber Begins!',
        body:
            'Previous season net cash: ${net >= 0 ? '+' : ''}\$${net.toStringAsFixed(1)}M. Trophy added to cabinet.',
        tag: 'SEASON',
        timestamp: 'Just now',
      ),
      ...news,
    ];
    HapticFeedback.heavyImpact();
    _saveSlot(activeSlot);
    notifyListeners();
  }

  void placeUserBid() {
    final lot = currentLot;
    if (lot == null) return;
    final nextBid = double.parse(
        (currentBidM + _auctionEngine.nextBidIncrement(currentBidM))
            .toStringAsFixed(1));
    if (nextBid > clubCashM) return;
    currentBidM = nextBid;
    currentLeader = clubName;
    HapticFeedback.lightImpact();
    final rival = _auctionEngine.simulateRivalCounterBid(
      lot: lot,
      currentBidM: currentBidM,
    );
    if (rival != null) {
      currentBidM = rival.bidM;
      currentLeader = rival.bidder;
    }
    notifyListeners();
  }

  void finalizeCurrentLot() {
    final lot = currentLot;
    if (lot == null) return;
    if (currentLeader == clubName && clubCashM >= currentBidM) {
      clubCashM = double.parse((clubCashM - currentBidM).toStringAsFixed(1));
      squad = [...squad, lot.player];
      soldLedger.insert(
        0,
        AuctionRecord(
          playerName: lot.player.name,
          teamName: clubName,
          priceM: currentBidM,
        ),
      );
      HapticFeedback.mediumImpact();
    } else if (currentLeader != 'Opening Bid') {
      soldLedger.insert(
        0,
        AuctionRecord(
          playerName: lot.player.name,
          teamName: currentLeader,
          priceM: currentBidM,
        ),
      );
    }
    currentLotIndex++;
    if (currentLot != null) {
      currentBidM = currentLot!.basePriceM;
      currentLeader = 'Opening Bid';
    }
    _saveSlot(activeSlot);
    notifyListeners();
  }

  Future<void> _saveSlot(int slot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'version': 2,
        'careerMode': careerMode.name,
        'clubName': clubName,
        'clubCashM': clubCashM,
        'boardConfidence': boardConfidence,
        'seasonNumber': seasonNumber,
        'squad': squad.map((p) => p.toJson()).toList(),
        'prospects': prospects.map((p) => p.toJson()).toList(),
        'staff': staff.map((s) => s.toJson()).toList(),
        'facilities': facilities.map((f) => f.toJson()).toList(),
        'trophies': trophies.map((t) => t.toJson()).toList(),
      });
      await prefs.setString(_slotKey(slot), payload);
    } catch (_) {
      // Non-fatal in headless tests
    }
  }

  Future<void> _loadSlot(int slot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_slotKey(slot));
      if (raw == null) {
        careerMode = CareerMode.club;
        clubName = SeedData.userClubName;
        squad = SeedData.initialSquad();
        prospects = SeedData.initialProspects();
        staff = SeedData.initialStaff();
        facilities = SeedData.initialFacilities();
        trophies = [];
        clubCashM = 18.4;
        boardConfidence = 84;
        seasonNumber = 1;
        return;
      }
      final data = jsonDecode(raw) as Map<String, dynamic>;
      careerMode =
          CareerMode.values.byName(data['careerMode'] as String? ?? 'club');
      clubName = data['clubName'] as String? ?? SeedData.userClubName;
      clubCashM = (data['clubCashM'] as num).toDouble();
      boardConfidence = data['boardConfidence'] as int;
      seasonNumber = data['seasonNumber'] as int;
      squad = (data['squad'] as List)
          .map((e) => Player.fromJson(e as Map<String, dynamic>))
          .toList();
      prospects = (data['prospects'] as List? ?? [])
          .map((e) => AcademyProspect.fromJson(e as Map<String, dynamic>))
          .toList();
      staff = (data['staff'] as List? ?? [])
          .map((e) => StaffMember.fromJson(e as Map<String, dynamic>))
          .toList();
      facilities = (data['facilities'] as List)
          .map((e) => Facility.fromJson(e as Map<String, dynamic>))
          .toList();
      trophies = (data['trophies'] as List? ?? [])
          .map((e) => TrophyRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (_) {
      // Fall back safely
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }
}
