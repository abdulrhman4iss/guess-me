import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/player.dart';

/// لوحة النقاط الزجاجية.
///
/// في وضع الفريقين تعرض الفريقين ونقاطهما، وفي الوضع الفردي تعرض
/// اللاعبين وعدد إجاباتهم الصحيحة. الفريق/اللاعب الحالي (المخمّن)
/// يظهر مميّزًا بإطار ذهبي.
class ScoreBoard extends StatelessWidget {
  const ScoreBoard({
    super.key,
    required this.teams,
    required this.players,
    required this.teamMode,
    this.currentGuesserId,
    this.playerScores = const {},
  });

  final List<Team> teams;
  final List<Player> players;
  final bool teamMode;

  /// معرّف اللاعب المخمّن الحالي (للتمييز).
  final String? currentGuesserId;

  /// عدد الإجابات الصحيحة لكل لاعب (مفتاحها اسم اللاعب) — للوضع الفردي.
  final Map<String, int> playerScores;

  @override
  Widget build(BuildContext context) {
    if (teamMode && teams.length >= 2) {
      return Row(
        children: teams
            .map((team) => Expanded(child: _TeamTile(
                  team: team,
                  highlighted: currentGuesserId != null &&
                      players.any((p) =>
                          p.id == currentGuesserId && p.teamId == team.id),
                )))
            .toList(),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: players.map((player) {
        final highlighted = player.id == currentGuesserId;
        return _PlayerChip(
          player: player,
          score: playerScores[player.name] ?? 0,
          highlighted: highlighted,
        );
      }).toList(),
    );
  }
}

class _TeamTile extends StatelessWidget {
  const _TeamTile({required this.team, required this.highlighted});

  final Team team;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final teamColor = Color(team.colorValue);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: highlighted
          ? AppTheme.glassGold(context)
          : AppTheme.glass(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: teamColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  team.name,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${team.score}',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: teamColor,
                  fontSize: 30,
                ),
          ),
          Text(
            'نقطة',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.player,
    required this.score,
    required this.highlighted,
  });

  final Player player;
  final int score;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: highlighted
          ? AppTheme.glassGold(context, radius: 999)
          : AppTheme.glass(context, radius: 999),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person, size: 18, color: AppTheme.goldLight),
          const SizedBox(width: 6),
          Text(
            player.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.2),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$score',
              style: const TextStyle(
                color: AppTheme.goldLight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
