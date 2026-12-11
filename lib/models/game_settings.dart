/// أوضاع اللعب المتاحة.
class GameModes {
  GameModes._();

  /// الوصف بالكلام فقط (بدون تمثيل).
  static const String talk = 'talk';

  /// مزيج من كل التصنيفات.
  static const String mixed = 'mixed';

  /// اختيار عشوائي تمامًا بغض النظر عن التصنيفات المختارة.
  static const String random = 'random';

  static const List<String> all = <String>[talk, mixed, random];

  static bool isValid(String mode) => all.contains(mode);
}

/// مدة الجولة المتاحة بالثواني.
const List<int> allowedRoundSeconds = <int>[30, 60, 90, 120];

/// إعدادات لعبة «مين أنا؟».
class GameSettings {
  const GameSettings({
    this.roundSeconds = 60,
    this.rounds = 3,
    this.mode = GameModes.talk,
    this.teamMode = false,
    this.categories = const <String>{},
    this.sounds = true,
    this.vibration = true,
  }) : assert(
          roundSeconds == 30 ||
              roundSeconds == 60 ||
              roundSeconds == 90 ||
              roundSeconds == 120,
          'roundSeconds must be 30, 60, 90 or 120',
        );

  /// مدة الجولة الواحدة بالثواني (30 أو 60 أو 90 أو 120).
  final int roundSeconds;

  /// عدد الجولات في المباراة.
  final int rounds;

  /// وضع اللعب: 'talk' أو 'mixed' أو 'random'.
  final String mode;

  /// هل اللعب بنظام الفرق؟
  final bool teamMode;

  /// التصنيفات المختارة. مجموعة فارغة تعني كل التصنيفات.
  final Set<String> categories;

  /// تشغيل المؤثرات الصوتية.
  final bool sounds;

  /// تشغيل الاهتزاز عند الإجابة.
  final bool vibration;

  GameSettings copyWith({
    int? roundSeconds,
    int? rounds,
    String? mode,
    bool? teamMode,
    Set<String>? categories,
    bool? sounds,
    bool? vibration,
  }) {
    return GameSettings(
      roundSeconds: roundSeconds ?? this.roundSeconds,
      rounds: rounds ?? this.rounds,
      mode: mode ?? this.mode,
      teamMode: teamMode ?? this.teamMode,
      categories: categories ?? this.categories,
      sounds: sounds ?? this.sounds,
      vibration: vibration ?? this.vibration,
    );
  }

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    final int seconds = (json['roundSeconds'] as num?)?.toInt() ?? 60;
    final String mode = json['mode'] as String? ?? GameModes.talk;
    return GameSettings(
      roundSeconds: allowedRoundSeconds.contains(seconds) ? seconds : 60,
      rounds: (json['rounds'] as num?)?.toInt() ?? 3,
      mode: GameModes.isValid(mode) ? mode : GameModes.talk,
      teamMode: json['teamMode'] as bool? ?? false,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const <String>{},
      sounds: json['sounds'] as bool? ?? true,
      vibration: json['vibration'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'roundSeconds': roundSeconds,
      'rounds': rounds,
      'mode': mode,
      'teamMode': teamMode,
      'categories': categories.toList(),
      'sounds': sounds,
      'vibration': vibration,
    };
  }
}
