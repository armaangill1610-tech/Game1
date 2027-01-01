import 'package:flutter/material.dart';

import 'screens/academy_screen.dart';
import 'screens/auction_screen.dart';
import 'screens/competitions_screen.dart';
import 'screens/finances_screen.dart';
import 'screens/home_hub_screen.dart';
import 'screens/hq_screen.dart';
import 'screens/match_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/squad_screen.dart';
import 'state/game_controller.dart';
import 'theme/pitchline_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PitchlineApp());
}

class PitchlineApp extends StatefulWidget {
  const PitchlineApp({super.key});

  @override
  State<PitchlineApp> createState() => _PitchlineAppState();
}

class _PitchlineAppState extends State<PitchlineApp> {
  final GameController _controller = GameController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _title {
    switch (_selectedIndex) {
      case 0:
        return 'Pitchline';
      case 1:
        return 'Match Center';
      case 2:
        return 'Squad & Tactics';
      case 3:
        return 'Club HQ';
      case 4:
        return 'Auction Hall';
      case 5:
        return 'Finances & Table';
      case 6:
        return 'Academy & Staff';
      case 7:
        return 'Competitions';
      default:
        return 'Settings & Roster';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final screens = [
          HomeHubScreen(
            controller: _controller,
            onNavigate: (i) => setState(() => _selectedIndex = i),
          ),
          MatchScreen(controller: _controller),
          SquadScreen(controller: _controller),
          HqScreen(controller: _controller),
          AuctionScreen(controller: _controller),
          FinancesScreen(controller: _controller),
          AcademyScreen(controller: _controller),
          CompetitionsScreen(
            controller: _controller,
            onStartTournamentMatch: (fmt) {
              _controller.startNewMatch(format: fmt);
              setState(() => _selectedIndex = 1);
            },
          ),
          SettingsScreen(controller: _controller),
        ];

        final accent = _controller.themeStyle.primaryColor;

        return MaterialApp(
          title: 'Pitchline Cricket Manager',
          debugShowCheckedModeBanner: false,
          theme: PitchlineTheme.dark(style: _controller.themeStyle),
          home: Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.sports_cricket,
                      color: accent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Competitions',
                  onPressed: () => setState(() => _selectedIndex = 7),
                  icon: Icon(
                    Icons.emoji_events_outlined,
                    color: _selectedIndex == 7
                        ? accent
                        : PitchlineColors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: 'Academy & Staff',
                  onPressed: () => setState(() => _selectedIndex = 6),
                  icon: Icon(
                    Icons.school_outlined,
                    color: _selectedIndex == 6
                        ? accent
                        : PitchlineColors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: 'Finances & Table',
                  onPressed: () => setState(() => _selectedIndex = 5),
                  icon: Icon(
                    Icons.leaderboard_outlined,
                    color: _selectedIndex == 5
                        ? accent
                        : PitchlineColors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: 'Settings & Roster',
                  onPressed: () => setState(() => _selectedIndex = 8),
                  icon: Icon(
                    Icons.tune,
                    color: _selectedIndex == 8
                        ? accent
                        : PitchlineColors.textPrimary,
                  ),
                ),
              ],
            ),
            body: screens[_selectedIndex],
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex > 4 ? 0 : _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Hub',
                ),
                NavigationDestination(
                  icon: Icon(Icons.sports_cricket_outlined),
                  selectedIcon: Icon(Icons.sports_cricket),
                  label: 'Match',
                ),
                NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups),
                  label: 'Squad',
                ),
                NavigationDestination(
                  icon: Icon(Icons.apartment_outlined),
                  selectedIcon: Icon(Icons.apartment),
                  label: 'HQ',
                ),
                NavigationDestination(
                  icon: Icon(Icons.gavel_outlined),
                  selectedIcon: Icon(Icons.gavel),
                  label: 'Auction',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
