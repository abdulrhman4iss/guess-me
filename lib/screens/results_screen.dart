import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/game_settings.dart';
import '../models/player.dart';
import '../models/round_result.dart';
import '../services/game_service.dart';
import 'game_screen.dart';

/// شاشة النتائج: نتائج كل جولة، ترتيب اللاعبين/الفريقين،
/// الفائز مع احتفال، وأزرار إعادة اللعب والعودة للرئيسية.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.results,
    required this.teams,
    required this.players,
    required this.playerCorrect,
    required this.settings,
  });

  final List<RoundResult> results;
  final List<Team> teams;
  final List<Player> players;

  /// عدد الإجابات الصحيحة لكل لاعب (مفتاحها اسم اللاعب).
  final Map<String, int> playerCorrect;
  final GameSettings settings;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final teamMode = settings.teamMode && teams.length >= 2;

    // الترتيب.
    final rankedTeams = List<Team>.from(teams)
      ..sort((a, b) => b.score.compareTo(a.score));
    final rankedPlayers = players.toList()
      ..sort((a, b) =>
          (playerCorrect[b.name] ?? 0).compareTo(playerCorrect[a.name] ?? 0));

    // الفائز (مع التعادل).
    String winnerText;
    if (teamMode) {
      final top = rankedTeams.first.score;
      final winners =
          rankedTeams.where((t) => t.score == top).toList();
      winnerText = winners.length > 1
          ? 'تعادل بين ${winners.map((t) => t.name).join(' و ')}!'
          : 'الفائز: ${winners.first.name}!';
    } else {
      final top = playerCorrect[rankedPlayers.first.name] ?? 0;
      final winners = rankedPlayers
          .where((p) => (playerCorrect[p.name] ?? 0) == top)
          .toList();
      winnerText = winners.length > 1
          ? 'تعادل بين ${winners.map((p) => p.name).join(' و ')}!'
          : 'الفائز: ${winners.first.name}!';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('النتائج'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: dark ? AppTheme.darkBackground : AppTheme.lightBackground,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            // الاحتفال بالفائز.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: AppTheme.glassGold(context),
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 64,
                      color: AppTheme.goldLight,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      winnerText,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: AppTheme.goldLight),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      teamMode
                          ? 'أحسنتم يا أبطال!'
                          : 'مبروك يا بطل!',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('الترتيب', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Container(
              decoration: AppTheme.glass(context),
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  if (teamMode)
                    for (var i = 0; i < rankedTeams.length; i++)
                      _RankRow(
                        rank: i + 1,
                        name: rankedTeams[i].name,
                        value: '${rankedTeams[i].score} نقطة',
                        color: Color(rankedTeams[i].colorValue),
                      )
                  else
                    for (var i = 0; i < rankedPlayers.length; i++)
                      _RankRow(
                        rank: i + 1,
                        name: rankedPlayers[i].name,
                        value:
                            '${playerCorrect[rankedPlayers[i].name] ?? 0} إجابة صحيحة',
                        color: AppTheme.gold,
                      ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('نتائج الجولات',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Container(
              decoration: AppTheme.glass(context),
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  for (var i = 0; i < results.length; i++)
                    _RoundRow(
                      roundNumber: i + 1,
                      result: results[i],
                      points: results[i].points,
                      teamName: _teamNameOf(results[i].teamId),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => _replay(context),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('إعادة اللعب'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              icon: const Icon(Icons.home_outlined),
              label: const Text('العودة للرئيسية'),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                '© issa',
                style: TextStyle(
                  color: AppTheme.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _teamNameOf(String? teamId) {
    if (teamId == null) return '';
    final index = teams.indexWhere((t) => t.id == teamId);
    return index >= 0 ? teams[index].name : '';
  }

  /// إعادة اللعب بنفس اللاعبين والفرق والإعدادات (بنقاط صفرية).
  void _replay(BuildContext context) {
    final freshTeams = GameService().resetScores(teams);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          players: players,
          teams: freshTeams,
          settings: settings,
        ),
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.name,
    required this.value,
    required this.color,
  });

  final int rank;
  final String name;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: rank == 1
                  ? AppTheme.gold
                  : (Theme.of(context).brightness == Brightness.dark
                      ? Colors.white12
                      : Colors.black12),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: rank == 1
                    ? AppTheme.ink
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(name, style: Theme.of(context).textTheme.titleMedium),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.goldLight,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _RoundRow extends StatelessWidget {
  const _RoundRow({
    required this.roundNumber,
    required this.result,
    required this.points,
    required this.teamName,
  });

  final int roundNumber;
  final RoundResult result;
  final int points;
  final String teamName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$roundNumber',
              style: const TextStyle(
                color: AppTheme.goldLight,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.playerName +
                      (teamName.isNotEmpty ? ' • $teamName' : ''),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'صح: ${result.correct}   •   تخطي: ${result.skipped}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Text(
            '$points نقطة',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.goldLight,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
