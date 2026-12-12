import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import '../models/character.dart';
import '../models/game_settings.dart';
import '../models/player.dart';
import '../models/round_result.dart';
import '../services/game_service.dart';
import '../services/sound_service.dart';
import '../services/tilt_service.dart';
import '../widgets/character_card.dart';
import '../widgets/confetti_burst.dart';
import '../widgets/glass.dart';
import '../widgets/score_board.dart';
import '../widgets/timer_bar.dart';
import 'results_screen.dart';

enum _Phase { ready, countdown, playing, paused, roundEnd }

/// شاشة اللعب.
///
/// - اللاعب المخمّن يضع الهاتف على جبهته، والفريق يرى بطاقة الشخصية.
/// - المؤقت مخفي عن المخمّن أصلًا (الشاشة باتجاه الفريق)، وشريط التقدّم
///   للفريق فقط، مع زر لإخفائه تمامًا والاعتماد على العدّاد الصوتي.
/// - صح / تخطي عبر زرّين كبيرين أو بإمالة الهاتف (تحت = صح، فوق = تخطي).
/// - التلميحات تظهر تدريجيًا مع مرور الوقت: الدولة ثم المهنة ثم العمل المشهور.
/// - الجولة تنتهي تلقائيًا مع المؤقت وتُحسب نقاطها.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.players,
    required this.teams,
    required this.settings,
    this.charactersPool,
  });

  final List<Player> players;
  final List<Team> teams;
  final GameSettings settings;

  /// كل الشخصيات المتاحة (الأصلية بدون المحذوفة + المضافة).
  /// إن لم تُمرَّر تُستخدم الشخصيات الأصلية فقط.
  final List<Character>? charactersPool;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameService _gameService = GameService();
  final TiltService _tiltService = TiltService();
  StreamSubscription<TiltAction>? _tiltSub;

  late List<Team> _teams;
  late List<Character> _deck;
  int _deckIndex = 0;
  Character? _current;
  Player? _guesser;

  _Phase _phase = _Phase.ready;
  int _countdown = 3;
  Timer? _countdownTimer;
  Timer? _roundTimer;

  int _round = 1;
  int _remaining = 0;

  /// المؤقت معزول في ValueNotifier حتى لا تُعاد بناء الشاشة كاملة
  /// كل ثانية — يُحدَّث شريط المؤقت فقط، وبطاقة الشخصية عند تغيّر
  /// مستوى التلميحات فقط. هذا سر السلاسة أثناء اللعب.
  final ValueNotifier<int> _remainingNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> _hintsNotifier = ValueNotifier<int>(0);
  int _correct = 0;
  int _skipped = 0;
  int _lastPoints = 0;
  bool _hideTimer = false;

  /// وميض أخضر/أحمر لحظي عند الإجابة، وانفجار نجوم عند الصح.
  Color? _flashColor;
  Timer? _flashTimer;
  int _confettiSeed = 0;
  bool _showConfetti = false;

  final Set<String> _playedIds = <String>{};
  final List<String> _playedNames = <String>[];
  final List<RoundResult> _results = [];
  final Map<String, int> _playerCorrect = {};

  @override
  void initState() {
    super.initState();
    _teams = widget.teams;
    _remaining = widget.settings.roundSeconds;
    _remainingNotifier.value = _remaining;
    _deck = _gameService.shuffleCharacters(
      _gameService.filterCharacters(
        categories: widget.settings.categories,
        mode: widget.settings.mode,
        source: widget.charactersPool,
      ),
    );
    _tiltSub = _tiltService.tiltStream.listen(_onTiltEvent);
    _tiltService.start();
    _startRound();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _roundTimer?.cancel();
    _flashTimer?.cancel();
    _tiltSub?.cancel();
    _tiltService.stop();
    _remainingNotifier.dispose();
    _hintsNotifier.dispose();
    super.dispose();
  }

  // ---------- الإمالة ----------

  void _onTiltEvent(TiltAction action) {
    if (!mounted || _phase != _Phase.playing) return;
    if (action == TiltAction.correct) {
      _onCorrect();
    } else if (action == TiltAction.skip) {
      _onSkip();
    }
  }

  // ---------- الجولة ----------

  void _startRound() {
    _pickGuesser();
    _correct = 0;
    _skipped = 0;
    _remaining = widget.settings.roundSeconds;
    _remainingNotifier.value = _remaining;
    _hintsNotifier.value = 0;
    _countdown = 3;
    _nextCharacter();
    // تنبيه أولًا: من اللاعب التالي؟ العدّ التنازلي لا يبدأ
    // إلا بعد ضغط «جاهز، ابدأ».
    setState(() => _phase = _Phase.ready);
  }

  void _onReadyPressed() {
    if (_phase != _Phase.ready) return;
    setState(() => _phase = _Phase.countdown);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_countdown <= 1) {
        timer.cancel();
        setState(() => _phase = _Phase.playing);
        _startTimer();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _pickGuesser() {
    final picked = _gameService.pickNextPlayer(
      widget.players,
      lastPlayerId: _guesser?.id,
    );
    _guesser = picked;
  }

  void _nextCharacter() {
    if (_deck.isEmpty) return;
    if (_deckIndex >= _deck.length) {
      // انتهت الرزمة: رزمة جديدة مخلوطة بدون الشخصيات التي ظهرت.
      _deck = _gameService.buildRoundDeck(
        categories: widget.settings.categories,
        mode: widget.settings.mode,
        excludeIds: _playedIds,
        source: widget.charactersPool,
      );
      _deckIndex = 0;
    }
    _current = _deck[_deckIndex++];
    if (_current != null) {
      _playedIds.add(_current!.id);
      _playedNames.add(_current!.name);
    }
  }

  /// شارة وضع اللعب الظاهرة على البطاقة.
  String get _styleLabel {
    switch (widget.settings.mode) {
      case GameModes.mixed:
        return 'مختلط — مزيج من كل التصنيفات';
      case GameModes.random:
        return 'عشوائي — كل الشخصيات';
      case GameModes.talk:
      default:
        return 'كلام فقط — بدون تمثيل';
    }
  }

  void _startTimer() {
    _roundTimer?.cancel();
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remaining <= 1) {
        timer.cancel();
        _endRound();
        return;
      }
      _remaining--;
      _remainingNotifier.value = _remaining;
      final hints = _revealedHints;
      if (_hintsNotifier.value != hints) {
        _hintsNotifier.value = hints;
      }
      // العدّاد الصوتي: تنبيه في آخر 5 ثوانٍ (يعمل حتى مع إخفاء الشريط).
      if (widget.settings.sounds && _remaining <= 5 && _remaining > 0) {
        SystemSound.play(SystemSoundType.alert);
      }
    });
  }

  void _pauseRound() {
    if (_phase != _Phase.playing) return;
    _roundTimer?.cancel();
    setState(() => _phase = _Phase.paused);
  }

  void _resumeRound() {
    if (_phase != _Phase.paused) return;
    setState(() => _phase = _Phase.playing);
    _startTimer();
  }

  void _endRound() {
    _roundTimer?.cancel();
    final result = RoundResult(
      playerName: _guesser?.name ?? '',
      teamId: _guesser?.teamId,
      correct: _correct,
      skipped: _skipped,
      charactersPlayed: List<String>.of(_playedNames),
    );
    _lastPoints = result.points;
    _teams = _gameService.applyRoundResultToTeams(_teams, result);
    if (_guesser != null) {
      _playerCorrect[_guesser!.name] =
          (_playerCorrect[_guesser!.name] ?? 0) + _correct;
    }
    _results.add(result);
    if (widget.settings.vibration) HapticFeedback.heavyImpact();
    if (widget.settings.sounds) {
      SystemSound.play(SystemSoundType.alert);
    }
    setState(() => _phase = _Phase.roundEnd);
  }

  void _onNextPressed() {
    if (_round >= widget.settings.rounds) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultsScreen(
            results: _results,
            teams: _teams,
            players: widget.players,
            playerCorrect: _playerCorrect,
            settings: widget.settings,
          ),
        ),
      );
    } else {
      setState(() => _round++);
      _startRound();
    }
  }

  // ---------- الإجابات ----------

  void _flash(Color color) {
    _flashTimer?.cancel();
    setState(() => _flashColor = color);
    _flashTimer = Timer(const Duration(milliseconds: 380), () {
      if (mounted) setState(() => _flashColor = null);
    });
  }

  void _onCorrect() {
    if (_phase != _Phase.playing || _current == null) return;
    if (widget.settings.sounds) unawaited(SoundService.playCorrect());
    if (widget.settings.vibration) HapticFeedback.heavyImpact();
    _flash(AppTheme.success);
    setState(() {
      _correct++;
      _confettiSeed++;
      _showConfetti = true;
      _nextCharacter();
    });
  }

  void _onSkip() {
    if (_phase != _Phase.playing || _current == null) return;
    if (widget.settings.sounds) unawaited(SoundService.playWrong());
    if (widget.settings.vibration) {
      HapticFeedback.mediumImpact();
      unawaited(Future<void>.delayed(const Duration(milliseconds: 140), () {
        if (mounted && widget.settings.vibration) {
          HapticFeedback.mediumImpact();
        }
      }));
    }
    _flash(AppTheme.danger);
    setState(() {
      _skipped++;
      _showConfetti = false;
      _nextCharacter();
    });
  }

  /// عدد التلميحات الظاهرة حسب الوقت المنقضي من الجولة.
  int get _revealedHints {
    final total = widget.settings.roundSeconds;
    if (total <= 0) return 3;
    final elapsed = total - _remaining;
    if (elapsed >= total * 0.75) return 3;
    if (elapsed >= total * 0.5) return 2;
    if (elapsed >= total * 0.25) return 1;
    return 0;
  }

  String get _guesserTeamName {
    if (!widget.settings.teamMode || _guesser?.teamId == null) return '';
    final index = _teams.indexWhere((t) => t.id == _guesser!.teamId);
    return index >= 0 ? _teams[index].name : '';
  }

  // ---------- الواجهة ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الجولة $_round من ${widget.settings.rounds}'),
        automaticallyImplyLeading: false,
        actions: [
          if (_phase == _Phase.playing)
            IconButton(
              tooltip: 'إيقاف مؤقت',
              onPressed: _pauseRound,
              icon: Icon(Icons.pause_circle_outline,
                  color: AppTheme.accent(context)),
            ),
          IconButton(
            tooltip: _hideTimer ? 'إظهار المؤقت' : 'إخفاء المؤقت',
            onPressed: () => setState(() => _hideTimer = !_hideTimer),
            icon: Icon(
              _hideTimer
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppTheme.accent(context),
            ),
          ),
        ],
      ),
      body: GlassBackground(
        child: _deck.isEmpty
            ? _buildEmptyDeck(context)
            : Stack(
                children: [
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                      child: Column(
                        children: [
                          ScoreBoard(
                            teams: _teams,
                            players: widget.players,
                            teamMode: widget.settings.teamMode,
                            currentGuesserId: _guesser?.id,
                            playerScores: _playerCorrect,
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<int>(
                            valueListenable: _remainingNotifier,
                            builder: (context, remaining, _) => TimerBar(
                              remainingSeconds: remaining,
                              totalSeconds: widget.settings.roundSeconds,
                              hidden: _hideTimer,
                            ),
                          ),
                          const SizedBox(height: 14),
                          GlassCard(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person,
                                    size: 22,
                                    color: AppTheme.accent(context)),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'المخمّن: ${_guesser?.name ?? ''}'
                                    '${_guesserTeamName.isNotEmpty ? ' • $_guesserTeamName' : ''}',
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: SingleChildScrollView(
                              child: _current == null
                                  ? const SizedBox.shrink()
                                  : ValueListenableBuilder<int>(
                                      valueListenable: _hintsNotifier,
                                      builder: (context, hints, _) =>
                                          CharacterCard(
                                        character: _current!,
                                        revealedHints: hints,
                                        styleLabel: _styleLabel,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 74,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.successDeep,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: _phase == _Phase.playing
                                        ? _onCorrect
                                        : null,
                                    icon: const Icon(Icons.check_rounded,
                                        size: 32),
                                    label: const Text(
                                      'صح',
                                      style: TextStyle(fontSize: 24),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: 74,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? const Color(0xFFFCA5A5)
                                              : AppTheme.dangerDeep,
                                      side: const BorderSide(
                                          color: AppTheme.danger, width: 1.8),
                                    ),
                                    onPressed: _phase == _Phase.playing
                                        ? _onSkip
                                        : null,
                                    icon: const Icon(Icons.close_rounded,
                                        size: 30),
                                    label: const Text(
                                      'تخطي',
                                      style: TextStyle(fontSize: 22),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'أمل الهاتف للأسفل = صح  •  للأعلى = تخطي',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            'صح: $_correct   •   تخطي: $_skipped',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    color: AppTheme.accent(context)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '© issa',
                            style: TextStyle(
                              color: AppTheme.gold,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_flashColor != null)
                    IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          color: _flashColor!.withValues(alpha: 0.22),
                          border: Border.all(
                              color: _flashColor!.withValues(alpha: 0.65),
                              width: 4),
                        ),
                      ),
                    ),
                  if (_showConfetti && _phase == _Phase.playing)
                    RepaintBoundary(
                      child: ConfettiBurst(
                          key: ValueKey<int>(_confettiSeed),
                          seed: _confettiSeed),
                    ),
                  if (_phase == _Phase.ready) _buildReadyOverlay(),
                  if (_phase == _Phase.countdown) _buildCountdownOverlay(),
                  if (_phase == _Phase.paused) _buildPausedOverlay(),
                  if (_phase == _Phase.roundEnd) _buildRoundEndOverlay(),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyDeck(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_outlined,
                size: 64, color: AppTheme.gold),
            const SizedBox(height: 16),
            Text(
              'لا توجد شخصيات في التصنيفات المختارة',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'ارجع واختر تصنيفات أخرى ثم ابدأ من جديد.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('العودة للإعداد'),
            ),
          ],
        ),
      ),
    );
  }

  /// شاشة التنبيه قبل كل جولة: من اللاعب التالي، وزر موافقة.
  /// العدّ التنازلي لا يبدأ إلا بعد ضغط «جاهز، ابدأ».
  Widget _buildReadyOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.15,
          colors: [
            const Color(0xFF14204A).withValues(alpha: 0.88),
            Colors.black.withValues(alpha: 0.90),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          width: double.infinity,
          gold: true,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.campaign_outlined,
                  size: 52, color: AppTheme.accent(context)),
              const SizedBox(height: 12),
              Text(
                'الجولة $_round من ${widget.settings.rounds}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'الدور على اللاعب',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                _guesser?.name ?? '',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AppTheme.accent(context),
                    ),
              ),
              if (_guesserTeamName.isNotEmpty) ...[
                const SizedBox(height: 8),
                Chip(label: Text(_guesserTeamName)),
              ],
              const SizedBox(height: 16),
              Text(
                'مرّر الهاتف له، يضعه على جبهته\nوالشاشة باتجاه الفريق',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: ElevatedButton.icon(
                  onPressed: _onReadyPressed,
                  icon: const Icon(Icons.play_arrow_rounded, size: 30),
                  label: const Text('جاهز، ابدأ',
                      style: TextStyle(fontSize: 22)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// غطاء الإيقاف المؤقت: المؤقت واقف حتى ضغط «استئناف».
  Widget _buildPausedOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.15,
          colors: [
            const Color(0xFF14204A).withValues(alpha: 0.88),
            Colors.black.withValues(alpha: 0.90),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          width: double.infinity,
          gold: true,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pause_circle_outline,
                  size: 56, color: AppTheme.accent(context)),
              const SizedBox(height: 12),
              Text(
                'إيقاف مؤقت',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'المتبقي: $_remaining ثانية',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: _resumeRound,
                  icon: const Icon(Icons.play_arrow_rounded, size: 28),
                  label:
                      const Text('استئناف', style: TextStyle(fontSize: 20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// غطاء العدّ التنازلي قبل كل جولة.
  Widget _buildCountdownOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.15,
          colors: [
            const Color(0xFF14204A).withValues(alpha: 0.88),
            Colors.black.withValues(alpha: 0.90),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'استعد يا ${_guesser?.name ?? ''}!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'ضع الهاتف على جبهتك\nوالشاشة باتجاه الفريق',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 18, height: 1.6),
          ),
          const SizedBox(height: 28),
          Text(
            '$_countdown',
            style: const TextStyle(
              color: AppTheme.goldLight,
              fontSize: 110,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  /// لوحة نهاية الجولة: النقاط والزر التالي.
  Widget _buildRoundEndOverlay() {
    final isLast = _round >= widget.settings.rounds;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.15,
          colors: [
            const Color(0xFF14204A).withValues(alpha: 0.88),
            Colors.black.withValues(alpha: 0.90),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          width: double.infinity,
          gold: true,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flag_outlined,
                  size: 52, color: AppTheme.accent(context)),
              const SizedBox(height: 10),
              Text(
                'انتهت الجولة $_round!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'المخمّن: ${_guesser?.name ?? ''}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _RoundStat(label: 'صح', value: '$_correct', ok: true),
                  _RoundStat(label: 'تخطي', value: '$_skipped', ok: false),
                  _RoundStat(
                      label: 'النقاط', value: '$_lastPoints', ok: true),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onNextPressed,
                  child: Text(isLast ? 'عرض النتائج' : 'الجولة التالية'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundStat extends StatelessWidget {
  const _RoundStat(
      {required this.label, required this.value, required this.ok});

  final String label;
  final String value;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: 36,
                color: ok
                    ? AppTheme.accent(context)
                    : AppTheme.muted(context),
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
