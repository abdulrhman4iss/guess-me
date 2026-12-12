import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/categories.dart';
import '../models/game_settings.dart';
import '../models/player.dart';
import '../services/custom_characters_service.dart';
import '../services/game_service.dart';
import '../services/settings_service.dart';
import '../widgets/glass.dart';
import '../widgets/issa_logo.dart';
import 'game_screen.dart';

/// أوضاع اللعب: القيم المخزّنة في [GameSettings.mode].
/// ('talk' = كلام فقط، 'mixed' = مزيج من كل التصنيفات، 'random' = عشوائي تمامًا).
const Map<String, String> kModeLabels = {
  GameModes.talk: 'كلام',
  GameModes.mixed: 'مختلط',
  GameModes.random: 'عشوائي',
};

/// شاشة الإعداد قبل بدء اللعب:
/// اللاعبون، وضع الفريقين، الوضع، مدة الجولة، عدد الجولات، التصنيفات.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final SettingsService _settingsService = SettingsService();

  final List<TextEditingController> _nameControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  bool _teamMode = false;
  bool _sounds = true;
  bool _vibration = true;
  String _mode = GameModes.talk;
  int _roundSeconds = 60;
  int _rounds = 5;
  final Set<String> _selectedCategories = Set.of(categoryNames);

  /// الفريق المختار لكل لاعب (فهرس اللاعب -> 'a' أو 'b').
  final Map<int, String> _playerTeam = {};

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final saved = await _settingsService.loadSettings();
    final savedNames = await _settingsService.loadPlayerNames();
    if (!mounted) return;
    setState(() {
      _teamMode = saved.teamMode;
      _sounds = saved.sounds;
      _vibration = saved.vibration;
      _mode = kModeLabels.containsKey(saved.mode) ? saved.mode : GameModes.talk;
      _roundSeconds = [30, 60, 90, 120].contains(saved.roundSeconds)
          ? saved.roundSeconds
          : 60;
      _rounds = saved.rounds < 1 ? 1 : (saved.rounds > 10 ? 10 : saved.rounds);
      _selectedCategories
        ..clear()
        ..addAll(saved.categories.isEmpty
            ? categoryNames
            : saved.categories.where(categoryNames.contains));
      if (_selectedCategories.isEmpty) {
        _selectedCategories.addAll(categoryNames);
      }
      // ملء أسماء اللاعبين المحفوظة من المرة السابقة.
      for (var i = 0;
          i < savedNames.length && i < _nameControllers.length;
          i++) {
        _nameControllers[i].text = savedNames[i];
      }
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in _nameControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addPlayer() {
    if (_nameControllers.length >= 10) return;
    setState(() => _nameControllers.add(TextEditingController()));
  }

  void _removePlayer(int index) {
    if (_nameControllers.length <= 2) return;
    setState(() {
      _nameControllers[index].dispose();
      _nameControllers.removeAt(index);
      _playerTeam.remove(index);
    });
  }

  String _teamOf(int index) => _playerTeam[index] ?? (index.isEven ? 'a' : 'b');

  /// إيموجي التصنيف من lib/data/categories.dart.
  String _emojiFor(String name) {
    for (final info in categories) {
      if (info.name == name) return info.emoji;
    }
    return '';
  }

  Future<void> _startGame() async {
    final names = _nameControllers
        .map((c) => c.text.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    if (names.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف لاعبين اثنين على الأقل')),
      );
      return;
    }
    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر تصنيفًا واحدًا على الأقل')),
      );
      return;
    }

    final teams = <Team>[];
    if (_teamMode) {
      teams.addAll([
        const Team(
            id: 'a',
            name: 'الفريق أ',
            colorValue: 0xFFD9A94A,
            score: 0),
        const Team(
            id: 'b',
            name: 'الفريق ب',
            colorValue: 0xFFE08A4C,
            score: 0),
      ]);
    }

    final players = <Player>[];
    for (var i = 0; i < names.length; i++) {
      players.add(Player(
        id: 'player_$i',
        name: names[i],
        teamId: _teamMode ? _teamOf(i) : null,
      ));
    }

    final settings = GameSettings(
      roundSeconds: _roundSeconds,
      rounds: _rounds,
      mode: _mode,
      teamMode: _teamMode,
      categories: Set<String>.of(_selectedCategories),
      sounds: _sounds,
      vibration: _vibration,
    );
    // الشخصيات المتاحة: الأصلية (بدون المحذوفة) + المضافة من اللاعبين.
    final pool = await CustomCharactersService().loadAllCharacters();
    final available = GameService().filterCharacters(
      categories: settings.categories,
      mode: settings.mode,
      source: pool,
    );
    if (!mounted) return;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'لا توجد شخصيات في التصنيفات المختارة — اختر تصنيفات أخرى أو أضف شخصيات من شاشة «الشخصيات»'),
        ),
      );
      return;
    }

    await _settingsService.saveSettings(settings);
    await _settingsService.savePlayerNames(names);

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          players: players,
          teams: teams,
          settings: settings,
          charactersPool: pool,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعداد اللعبة'),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: CircularIssaLogo(
              isDark: Theme.of(context).brightness == Brightness.dark,
              size: 40,
            ),
          ),
        ],
      ),
      body: GlassBackground(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  const _SectionTitle(
                      icon: Icons.group_outlined, title: 'اللاعبون'),
                  _GlassSection(
                    child: Column(
                      children: [
                        for (var i = 0; i < _nameControllers.length; i++) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _nameControllers[i],
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: 'اسم اللاعب ${i + 1}',
                                    hintText: 'مثال: عيسى',
                                    prefixIcon: const Icon(
                                        Icons.person_outline),
                                  ),
                                ),
                              ),
                              if (_nameControllers.length > 2)
                                IconButton(
                                  tooltip: 'حذف اللاعب',
                                  onPressed: () => _removePlayer(i),
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.redAccent,
                                  ),
                                ),
                            ],
                          ),
                          if (_teamMode)
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 8, bottom: 4),
                              child: Row(
                                children: [
                                  const Text('الفريق: '),
                                  ChoiceChip(
                                    label: const Text('الفريق أ'),
                                    selected: _teamOf(i) == 'a',
                                    onSelected: (_) => setState(
                                        () => _playerTeam[i] = 'a'),
                                  ),
                                  const SizedBox(width: 8),
                                  ChoiceChip(
                                    label: const Text('الفريق ب'),
                                    selected: _teamOf(i) == 'b',
                                    onSelected: (_) => setState(
                                        () => _playerTeam[i] = 'b'),
                                  ),
                                ],
                              ),
                            ),
                          if (i < _nameControllers.length - 1)
                            const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _addPlayer,
                            icon: const Icon(Icons.add),
                            label: const Text('إضافة لاعب'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle(
                      icon: Icons.volume_up_outlined,
                      title: 'الصوت والاهتزاز'),
                  _GlassSection(
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.music_note_outlined),
                          title: const Text('الصوت'),
                          subtitle: const Text(
                              'نغمة عند الصح وطنين عند التخطي — ألغِها إن لم تعجبك'),
                          value: _sounds,
                          onChanged: (value) =>
                              setState(() => _sounds = value),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.vibration),
                          title: const Text('الاهتزاز'),
                          subtitle:
                              const Text('اهتزاز عند الصح والتخطي'),
                          value: _vibration,
                          onChanged: (value) =>
                              setState(() => _vibration = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: const Text('وضع الفريقين'),
                    subtitle: const Text('فريق أ ضد فريق ب'),
                    value: _teamMode,
                    onChanged: (value) =>
                        setState(() => _teamMode = value),
                  ),
                  const SizedBox(height: 12),
                  const _SectionTitle(
                      icon: Icons.style_outlined, title: 'وضع اللعب'),
                  _GlassSection(
                    child: SegmentedButton<String>(
                      segments: kModeLabels.entries
                          .map((e) => ButtonSegment<String>(
                                value: e.key,
                                label: Text(e.value),
                              ))
                          .toList(),
                      selected: {_mode},
                      onSelectionChanged: (selected) =>
                          setState(() => _mode = selected.first),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle(
                      icon: Icons.timer_outlined, title: 'مدة الجولة'),
                  _GlassSection(
                    child: Wrap(
                      spacing: 8,
                      children: [30, 60, 90, 120].map((seconds) {
                        return ChoiceChip(
                          label: Text('$seconds ثانية'),
                          selected: _roundSeconds == seconds,
                          onSelected: (_) =>
                              setState(() => _roundSeconds = seconds),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle(
                      icon: Icons.repeat_outlined, title: 'عدد الجولات'),
                  _GlassSection(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'جولة أقل',
                          onPressed: _rounds > 1
                              ? () => setState(() => _rounds--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        GlassCard(
                          gold: true,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          child: Text(
                            '$_rounds جولات',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppTheme.accent(context)),
                          ),
                        ),
                        IconButton(
                          tooltip: 'جولة أكثر',
                          onPressed: _rounds < 10
                              ? () => setState(() => _rounds++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const _SectionTitle(
                          icon: Icons.category_outlined,
                          title: 'التصنيفات'),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() =>
                            _selectedCategories.addAll(categoryNames)),
                        child: const Text('تحديد الكل'),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedCategories.clear()),
                        child: const Text('إلغاء الكل'),
                      ),
                    ],
                  ),
                  _GlassSection(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categoryNames.map((category) {
                        final selected =
                            _selectedCategories.contains(category);
                        return FilterChip(
                          label: Text(
                              '${_emojiFor(category)} $category'),
                          selected: selected,
                          onSelected: (value) => setState(() {
                            if (value) {
                              _selectedCategories.add(category);
                            } else {
                              _selectedCategories.remove(category);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: _startGame,
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text('ابدأ اللعب'),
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
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppTheme.gold),
          const SizedBox(width: 8),
          Icon(icon, size: 20, color: AppTheme.accent(context)),
          const SizedBox(width: 6),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _GlassSection extends StatelessWidget {
  const _GlassSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      width: double.infinity,
      child: child,
    );
  }
}
