/// نموذج شخصية واحدة في لعبة «مين أنا؟».
class Character {
  const Character({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.country,
    required this.profession,
    required this.famousWork,
    required this.hints,
  });

  /// معرّف فريد وثابت، مثل `arab_01`.
  final String id;

  /// اسم الشخصية بالعربية.
  final String name;

  /// اسم التصنيف الذي تنتمي إليه، ويجب أن يكون من قائمة التصنيفات.
  final String category;

  /// وصف قصير بالعربية.
  final String description;

  /// الدولة التي تنتمي إليها الشخصية (تُستخدم لتلميح «من أي دولة؟»).
  final String country;

  /// المهنة أو نوع الشخصية.
  final String profession;

  /// أشهر عمل أو أغنية أو إنجاز.
  final String famousWork;

  /// 3 تلميحات بالعربية تساعد في التخمين.
  final List<String> hints;

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      country: json['country'] as String,
      profession: json['profession'] as String,
      famousWork: json['famousWork'] as String,
      hints: (json['hints'] as List<dynamic>).map((e) => e as String).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'country': country,
      'profession': profession,
      'famousWork': famousWork,
      'hints': hints,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Character && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
