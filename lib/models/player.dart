/// لاعب واحد في اللعبة.
class Player {
  const Player({
    required this.id,
    required this.name,
    this.teamId,
  });

  /// معرّف فريد للاعب.
  final String id;

  /// اسم اللاعب.
  final String name;

  /// معرّف الفريق الذي ينتمي إليه، أو null في وضع اللعب الفردي.
  final String? teamId;

  Player copyWith({String? id, String? name, String? teamId}) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      teamId: teamId ?? this.teamId,
    );
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      teamId: json['teamId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'teamId': teamId,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// فريق في وضع الفرق.
class Team {
  const Team({
    required this.id,
    required this.name,
    required this.colorValue,
    this.score = 0,
  });

  /// معرّف فريد للفريق.
  final String id;

  /// اسم الفريق.
  final String name;

  /// لون الفريق كقيمة عددية (Color.value) ليُحفظ بسهولة.
  final int colorValue;

  /// مجموع نقاط الفريق.
  final int score;

  Team copyWith({String? id, String? name, int? colorValue, int? score}) {
    return Team(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      score: score ?? this.score,
    );
  }

  /// فريق جديد بنقطة إضافية واحدة.
  Team withExtraPoint() => copyWith(score: score + 1);

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'score': score,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Team && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
