enum PlayerRole { batter, bowler, allRounder, keeper }

enum BattingIntent { defend, balanced, attack }

enum BowlingPlan { lineLength, yorker, shortBall, spinTrap }

enum MatchFormat { t20, odi, test }

extension MatchFormatX on MatchFormat {
  int get totalOvers {
    switch (this) {
      case MatchFormat.t20:
        return 20;
      case MatchFormat.odi:
        return 50;
      case MatchFormat.test:
        return 90;
    }
  }

  String get label {
    switch (this) {
      case MatchFormat.t20:
        return 'T20';
      case MatchFormat.odi:
        return 'ODI';
      case MatchFormat.test:
        return 'TEST';
    }
  }
}

enum DrsVerdict { out, notOut, umpiresCall }

enum CareerMode { club, national, dualJob, createClub }

extension CareerModeX on CareerMode {
  String get label {
    switch (this) {
      case CareerMode.club:
        return 'Club Career';
      case CareerMode.national:
        return 'National Team';
      case CareerMode.dualJob:
        return 'Dual Job';
      case CareerMode.createClub:
        return 'Create-a-Club';
    }
  }
}

class Player {
  final String id;
  final String name;
  final PlayerRole role;
  final int age;
  final int batting;
  final int bowling;
  final int fielding;
  final int fitness; // 0-100
  final int morale; // 0-100
  final int form; // 0-100
  final double wageMillions;
  final bool isCaptain;
  final bool isKeeper;

  const Player({
    required this.id,
    required this.name,
    required this.role,
    required this.age,
    required this.batting,
    required this.bowling,
    required this.fielding,
    required this.fitness,
    required this.morale,
    required this.form,
    required this.wageMillions,
    this.isCaptain = false,
    this.isKeeper = false,
  });

  int get overall {
    switch (role) {
      case PlayerRole.batter:
        return ((batting * 0.65) + (fielding * 0.2) + (form * 0.15)).round();
      case PlayerRole.bowler:
        return ((bowling * 0.65) + (fielding * 0.2) + (form * 0.15)).round();
      case PlayerRole.allRounder:
        return ((batting * 0.4) + (bowling * 0.4) + (fielding * 0.2)).round();
      case PlayerRole.keeper:
        return ((batting * 0.5) + (fielding * 0.35) + (form * 0.15)).round();
    }
  }

  String get roleLabel {
    switch (role) {
      case PlayerRole.batter:
        return 'BAT';
      case PlayerRole.bowler:
        return 'BOWL';
      case PlayerRole.allRounder:
        return 'AR';
      case PlayerRole.keeper:
        return 'WK';
    }
  }

  Player copyWith({
    int? age,
    int? batting,
    int? bowling,
    int? fitness,
    int? morale,
    int? form,
    bool? isCaptain,
    bool? isKeeper,
  }) {
    return Player(
      id: id,
      name: name,
      role: role,
      age: age ?? this.age,
      batting: batting ?? this.batting,
      bowling: bowling ?? this.bowling,
      fielding: fielding,
      fitness: fitness ?? this.fitness,
      morale: morale ?? this.morale,
      form: form ?? this.form,
      wageMillions: wageMillions,
      isCaptain: isCaptain ?? this.isCaptain,
      isKeeper: isKeeper ?? this.isKeeper,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.name,
        'age': age,
        'batting': batting,
        'bowling': bowling,
        'fielding': fielding,
        'fitness': fitness,
        'morale': morale,
        'form': form,
        'wageMillions': wageMillions,
        'isCaptain': isCaptain,
        'isKeeper': isKeeper,
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as String,
        name: json['name'] as String,
        role: PlayerRole.values.byName(json['role'] as String),
        age: json['age'] as int,
        batting: json['batting'] as int,
        bowling: json['bowling'] as int,
        fielding: json['fielding'] as int,
        fitness: json['fitness'] as int,
        morale: json['morale'] as int,
        form: json['form'] as int,
        wageMillions: (json['wageMillions'] as num).toDouble(),
        isCaptain: json['isCaptain'] as bool? ?? false,
        isKeeper: json['isKeeper'] as bool? ?? false,
      );
}

class AcademyProspect {
  final String id;
  final String name;
  final PlayerRole role;
  final int age;
  final int currentOvr;
  final int potentialMin;
  final int potentialMax;
  final String assessmentBand; // Wonderkid, First-XI Ready, Prospect, Late Bloomer
  final double promoteFeeM;

  const AcademyProspect({
    required this.id,
    required this.name,
    required this.role,
    required this.age,
    required this.currentOvr,
    required this.potentialMin,
    required this.potentialMax,
    required this.assessmentBand,
    required this.promoteFeeM,
  });

  Player toSeniorPlayer() => Player(
        id: id,
        name: name,
        role: role,
        age: age,
        batting: role == PlayerRole.bowler ? 32 : currentOvr + 2,
        bowling: role == PlayerRole.batter || role == PlayerRole.keeper
            ? 20
            : currentOvr + 2,
        fielding: currentOvr,
        fitness: 95,
        morale: 90,
        form: 78,
        wageMillions: 0.4,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.name,
        'age': age,
        'currentOvr': currentOvr,
        'potentialMin': potentialMin,
        'potentialMax': potentialMax,
        'assessmentBand': assessmentBand,
        'promoteFeeM': promoteFeeM,
      };

  factory AcademyProspect.fromJson(Map<String, dynamic> json) =>
      AcademyProspect(
        id: json['id'] as String,
        name: json['name'] as String,
        role: PlayerRole.values.byName(json['role'] as String),
        age: json['age'] as int,
        currentOvr: json['currentOvr'] as int,
        potentialMin: json['potentialMin'] as int,
        potentialMax: json['potentialMax'] as int,
        assessmentBand: json['assessmentBand'] as String,
        promoteFeeM: (json['promoteFeeM'] as num).toDouble(),
      );
}

class StaffMember {
  final String id;
  final String name;
  final String specialty; // Batting, Bowling, Physio, Scouting
  final int rating; // 1..5 stars
  final double annualWageM;
  final bool hired;

  const StaffMember({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.annualWageM,
    this.hired = false,
  });

  StaffMember copyWith({bool? hired}) => StaffMember(
        id: id,
        name: name,
        specialty: specialty,
        rating: rating,
        annualWageM: annualWageM,
        hired: hired ?? this.hired,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'specialty': specialty,
        'rating': rating,
        'annualWageM': annualWageM,
        'hired': hired,
      };

  factory StaffMember.fromJson(Map<String, dynamic> json) => StaffMember(
        id: json['id'] as String,
        name: json['name'] as String,
        specialty: json['specialty'] as String,
        rating: json['rating'] as int,
        annualWageM: (json['annualWageM'] as num).toDouble(),
        hired: json['hired'] as bool? ?? false,
      );
}

class Facility {
  final String id;
  final String name;
  final String category;
  final int level; // 1..5
  final int maxLevel;
  final double baseUpgradeCostM;
  final String effectPerLevel;

  const Facility({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
    this.maxLevel = 5,
    required this.baseUpgradeCostM,
    required this.effectPerLevel,
  });

  double get nextUpgradeCostM =>
      double.parse((baseUpgradeCostM * level * 1.15).toStringAsFixed(1));

  bool get isMaxed => level >= maxLevel;

  Facility copyWith({int? level}) => Facility(
        id: id,
        name: name,
        category: category,
        level: level ?? this.level,
        maxLevel: maxLevel,
        baseUpgradeCostM: baseUpgradeCostM,
        effectPerLevel: effectPerLevel,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'level': level,
        'maxLevel': maxLevel,
        'baseUpgradeCostM': baseUpgradeCostM,
        'effectPerLevel': effectPerLevel,
      };

  factory Facility.fromJson(Map<String, dynamic> json) => Facility(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        level: json['level'] as int,
        maxLevel: json['maxLevel'] as int? ?? 5,
        baseUpgradeCostM: (json['baseUpgradeCostM'] as num).toDouble(),
        effectPerLevel: json['effectPerLevel'] as String,
      );
}

class DrsDecision {
  final String ballLabel;
  final String appealType; // LBW or Caught Behind
  final String pitching;
  final String impact;
  final String wickets;
  final bool edgeDetected;
  final List<double> ultraEdgeWaveform;
  final double pitchX;
  final double pitchY;
  final double stumpImpactX;
  final double stumpImpactY;
  final DrsVerdict verdict;
  final String summary;

  const DrsDecision({
    required this.ballLabel,
    required this.appealType,
    required this.pitching,
    required this.impact,
    required this.wickets,
    required this.edgeDetected,
    required this.ultraEdgeWaveform,
    required this.pitchX,
    required this.pitchY,
    required this.stumpImpactX,
    required this.stumpImpactY,
    required this.verdict,
    required this.summary,
  });
}

class BallEvent {
  final int overNumber;
  final int ballInOver;
  final int runs;
  final bool isWicket;
  final bool isExtra;
  final String shortTag;
  final String commentary;
  final String strikerName;
  final String bowlerName;
  final DrsDecision? drsOpportunity;

  const BallEvent({
    required this.overNumber,
    required this.ballInOver,
    required this.runs,
    required this.isWicket,
    required this.isExtra,
    required this.shortTag,
    required this.commentary,
    required this.strikerName,
    required this.bowlerName,
    this.drsOpportunity,
  });

  String get overLabel => '$overNumber.$ballInOver';
}

class BatterLine {
  final String name;
  final int runs;
  final int balls;
  final int fours;
  final int sixes;
  final bool out;

  const BatterLine({
    required this.name,
    this.runs = 0,
    this.balls = 0,
    this.fours = 0,
    this.sixes = 0,
    this.out = false,
  });

  double get strikeRate => balls == 0 ? 0.0 : (runs * 100.0) / balls;

  BatterLine addBall({required int runsScored, required bool dismissed}) =>
      BatterLine(
        name: name,
        runs: runs + runsScored,
        balls: balls + 1,
        fours: fours + (runsScored == 4 ? 1 : 0),
        sixes: sixes + (runsScored == 6 ? 1 : 0),
        out: out || dismissed,
      );
}

class BowlerLine {
  final String name;
  final int balls;
  final int runsConceded;
  final int wickets;

  const BowlerLine({
    required this.name,
    this.balls = 0,
    this.runsConceded = 0,
    this.wickets = 0,
  });

  String get oversText => '${balls ~/ 6}.${balls % 6}';
  double get economy => balls == 0 ? 0.0 : (runsConceded * 6.0) / balls;

  BowlerLine addBall({
    required int runs,
    required bool isWicket,
    required bool isExtra,
  }) =>
      BowlerLine(
        name: name,
        balls: isExtra ? balls : balls + 1,
        runsConceded: runsConceded + runs,
        wickets: wickets + (isWicket ? 1 : 0),
      );
}

class AuctionLot {
  final Player player;
  final double basePriceM;
  final String origin;

  const AuctionLot({
    required this.player,
    required this.basePriceM,
    required this.origin,
  });
}

class AuctionRecord {
  final String playerName;
  final String teamName;
  final double priceM;

  const AuctionRecord({
    required this.playerName,
    required this.teamName,
    required this.priceM,
  });
}

class LeagueStanding {
  final String teamName;
  final int played;
  final int won;
  final int lost;
  final double nrr;
  final bool isUserTeam;

  const LeagueStanding({
    required this.teamName,
    required this.played,
    required this.won,
    required this.lost,
    required this.nrr,
    this.isUserTeam = false,
  });

  int get points => won * 2;
}

class TrophyRecord {
  final int season;
  final String title;
  final String format;

  const TrophyRecord({
    required this.season,
    required this.title,
    required this.format,
  });

  Map<String, dynamic> toJson() => {
        'season': season,
        'title': title,
        'format': format,
      };

  factory TrophyRecord.fromJson(Map<String, dynamic> json) => TrophyRecord(
        season: json['season'] as int,
        title: json['title'] as String,
        format: json['format'] as String,
      );
}

class DailyChallenge {
  final String title;
  final String scenario;
  final int targetRuns;
  final int startRuns;
  final int startWickets;
  final int oversRemaining;

  const DailyChallenge({
    required this.title,
    required this.scenario,
    required this.targetRuns,
    required this.startRuns,
    required this.startWickets,
    required this.oversRemaining,
  });
}

class NewsItem {
  final String title;
  final String body;
  final String tag;
  final String timestamp;

  const NewsItem({
    required this.title,
    required this.body,
    required this.tag,
    required this.timestamp,
  });
}
