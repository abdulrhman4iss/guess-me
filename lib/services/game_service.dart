import 'dart:math';

import '../data/categories.dart';
import '../data/characters.dart';
import '../models/character.dart';
import '../models/game_settings.dart';
import '../models/player.dart';
import '../models/round_result.dart';

/// نقاط الإجابة الصحيحة.
const int pointsForCorrect = 1;

/// نقاط التخطي.
const int pointsForSkip = 0;

/// نقاط إجابة واحدة: 1 للصحيحة، و0 للتخطي.
int pointsForAnswer(bool correct) => correct ? pointsForCorrect : pointsForSkip;

/// منطق اللعبة: اختيار اللاعبين والشخصيات والفلترة وحساب النقاط والفرق.
class GameService {
  GameService({Random? random}) : _random = random ?? Random();

  final Random _random;

  // ---------- اللاعبون ----------

  /// اختيار لاعب عشوائي من القائمة بدون تكرار اللاعب السابق مباشرة.
  /// إن كان لاعب واحد فقط فهو المختار دائمًا.
  /// [lastPlayerId] هو معرّف اللاعب الذي لعب الجولة السابقة (أو null).
  Player pickNextPlayer(List<Player> players, {String? lastPlayerId}) {
    if (players.isEmpty) {
      throw StateError('لا يوجد لاعبون للاختيار منهم');
    }
    if (players.length == 1 || lastPlayerId == null) {
      return players[_random.nextInt(players.length)];
    }
    final List<Player> others =
        players.where((p) => p.id != lastPlayerId).toList();
    if (others.isEmpty) {
      return players.first;
    }
    return others[_random.nextInt(others.length)];
  }

  // ---------- الشخصيات والجولات ----------

  /// فلترة الشخصيات حسب التصنيفات المختارة والوضع.
  ///
  /// - [categories]: التصنيفات المختارة، والفارغة تعني كل التصنيفات.
  /// - [mode]: `'talk'` يستبعد «شخصيات صعبة» لأنها تحتاج وصفًا أصعب،
  ///   و`'mixed'` يأخذ مزيجًا من كل التصنيفات المختارة،
  ///   و`'random'` يتجاهل التصنيفات ويختار من كل الشخصيات.
  List<Character> filterCharacters({
    Set<String> categories = const <String>{},
    String mode = GameModes.talk,
    List<Character>? source,
  }) {
    // المصدر الافتراضي هو الشخصيات الأصلية، ويمكن تمرير قائمة
    // تشمل الشخصيات المضافة وبدون الأصلية المحذوفة.
    final List<Character> all = source ?? characters;
    List<Character> pool;
    if (mode == GameModes.random) {
      pool = List<Character>.of(all);
    } else if (categories.isEmpty) {
      pool = List<Character>.of(all);
    } else {
      pool = all.where((c) => categories.contains(c.category)).toList();
    }
    if (mode == GameModes.talk) {
      pool = pool.where((c) => c.category != 'شخصيات صعبة').toList();
    }
    return pool;
  }

  /// خلط الشخصيات بدون تكرار داخل الجولة الواحدة.
  /// تُستبعد الشخصيات التي ظهرت من قبل في هذه المباراة عبر [excludeIds]
  /// ما دام في الرصيد ما يكفي، وإلا يُعاد استخدام القائمة كاملة.
  List<Character> buildRoundDeck({
    Set<String> categories = const <String>{},
    String mode = GameModes.talk,
    Set<String> excludeIds = const <String>{},
    List<Character>? source,
  }) {
    final List<Character> pool = filterCharacters(
      categories: categories,
      mode: mode,
      source: source,
    );
    List<Character> deck = pool
        .where((c) => !excludeIds.contains(c.id))
        .toList();
    if (deck.isEmpty) {
      deck = List<Character>.of(pool);
    }
    deck.shuffle(_random);
    return deck;
  }

  /// نسخة مختصرة: خلط قائمة شخصيات جاهزة بدون تكرار.
  List<Character> shuffleCharacters(List<Character> source) {
    final List<Character> deck = List<Character>.of(source);
    deck.shuffle(_random);
    return deck;
  }

  // ---------- حالة جولة جارية ----------

  List<Character> _deck = <Character>[];
  int _deckIndex = 0;
  int _correct = 0;
  int _skipped = 0;
  final List<String> _playedNames = <String>[];
  Player? _currentPlayer;
  String? _currentTeamId;

  /// الشخصية الحالية على الشاشة، أو null إن انتهت الرزمة.
  Character? get currentCharacter =>
      _deckIndex < _deck.length ? _deck[_deckIndex] : null;

  /// هل بقيت شخصيات في رزمة الجولة؟
  bool get hasNextCharacter => _deckIndex < _deck.length;

  int get correctCount => _correct;
  int get skippedCount => _skipped;

  /// بدء جولة جديدة للاعب [player] برزمة مخلوطة بدون تكرار.
  void startRound({
    required Player player,
    Set<String> categories = const <String>{},
    String mode = GameModes.talk,
    Set<String> excludeIds = const <String>{},
    String? teamId,
  }) {
    _currentPlayer = player;
    _currentTeamId = teamId ?? player.teamId;
    _deck = buildRoundDeck(
      categories: categories,
      mode: mode,
      excludeIds: excludeIds,
    );
    _deckIndex = 0;
    _correct = 0;
    _skipped = 0;
    _playedNames.clear();
  }

  /// تسجيل إجابة على الشخصية الحالية والانتقال للتالية.
  /// تُحسب نقطة واحدة للصحيحة ولا شيء للتخطي.
  /// ترجع نقاط هذه الإجابة (1 أو 0).
  int answerCurrent(bool correct) {
    final Character? character = currentCharacter;
    if (character == null) {
      return 0;
    }
    _playedNames.add(character.name);
    if (correct) {
      _correct++;
    } else {
      _skipped++;
    }
    _deckIndex++;
    return pointsForAnswer(correct);
  }

  /// إنهاء الجولة وإرجاع نتيجتها.
  RoundResult finishRound() {
    final Player? player = _currentPlayer;
    if (player == null) {
      throw StateError('لا توجد جولة جارية لإنهائها');
    }
    return RoundResult(
      playerName: player.name,
      teamId: _currentTeamId,
      correct: _correct,
      skipped: _skipped,
      charactersPlayed: List<String>.of(_playedNames),
    );
  }

  // ---------- الفرق والنقاط ----------

  /// إضافة نقاط جولة إلى فريقها في قائمة الفرق.
  /// ترجع قائمة جديدة بالفرق بعد التحديث.
  List<Team> applyRoundResultToTeams(
    List<Team> teams,
    RoundResult result,
  ) {
    final String? teamId = result.teamId;
    if (teamId == null) {
      return teams;
    }
    return teams
        .map(
          (team) => team.id == teamId
              ? team.copyWith(score: team.score + result.points)
              : team,
        )
        .toList();
  }

  /// إضافة نقطة واحدة لفريق معيّن.
  List<Team> addPointToTeam(List<Team> teams, String teamId) {
    return teams
        .map(
          (team) => team.id == teamId ? team.withExtraPoint() : team,
        )
        .toList();
  }

  /// الفريق المتصدر (الأعلى نقاطًا)، أو null إن لم توجد فرق.
  Team? leadingTeam(List<Team> teams) {
    if (teams.isEmpty) {
      return null;
    }
    Team leader = teams.first;
    for (final Team team in teams.skip(1)) {
      if (team.score > leader.score) {
        leader = team;
      }
    }
    return leader;
  }

  /// تصفير نقاط كل الفرق لمباراة جديدة.
  List<Team> resetScores(List<Team> teams) {
    return teams.map((team) => team.copyWith(score: 0)).toList();
  }

  /// فريقان افتراضيان جاهزان لوضع الفرق.
  static List<Team> defaultTeams() {
    return <Team>[
      const Team(id: 'team_a', name: 'الفريق الأول', colorValue: 0xFFE53935),
      const Team(id: 'team_b', name: 'الفريق الثاني', colorValue: 0xFF1E88E5),
    ];
  }

  /// التحقق من أن كل أسماء التصنيفات المختارة موجودة فعلًا.
  static bool areValidCategories(Set<String> selected) {
    return selected.every((name) => categoryNames.contains(name));
  }
}
