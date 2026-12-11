/// نتيجة جولة واحدة للاعب (أو لفريق عبر [teamId]).
class RoundResult {
  const RoundResult({
    required this.playerName,
    this.teamId,
    this.correct = 0,
    this.skipped = 0,
    this.charactersPlayed = const <String>[],
  });

  /// اسم اللاعب الذي لعب الجولة.
  final String playerName;

  /// معرّف الفريق إن كانت الجولة ضمن وضع الفرق، وإلا null.
  final String? teamId;

  /// عدد الإجابات الصحيحة في الجولة.
  final int correct;

  /// عدد الشخصيات التي تم تخطيها في الجولة.
  final int skipped;

  /// أسماء الشخصيات التي ظهرت في الجولة بالترتيب.
  final List<String> charactersPlayed;

  /// مجموع الشخصيات التي ظهرت في الجولة.
  int get totalPlayed => correct + skipped;

  /// دقة اللاعب في الجولة (0.0 إلى 1.0)، و0 إن لم تظهر أي شخصية.
  double get accuracy =>
      totalPlayed == 0 ? 0.0 : correct / totalPlayed;

  /// نقاط الجولة: نقطة واحدة لكل إجابة صحيحة، ولا شيء للتخطي.
  int get points => correct;

  factory RoundResult.fromJson(Map<String, dynamic> json) {
    return RoundResult(
      playerName: json['playerName'] as String,
      teamId: json['teamId'] as String?,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      skipped: (json['skipped'] as num?)?.toInt() ?? 0,
      charactersPlayed: (json['charactersPlayed'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'playerName': playerName,
      'teamId': teamId,
      'correct': correct,
      'skipped': skipped,
      'charactersPlayed': charactersPlayed,
    };
  }
}
