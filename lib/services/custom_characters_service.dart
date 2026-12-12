import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/characters.dart';
import '../models/character.dart';

/// إدارة الشخصيات التي يضيفها اللاعبون بأنفسهم، والشخصيات الأصلية
/// التي حذفوها (تُخفى فقط ويمكن استعادتها).
///
/// - الشخصيات المضافة تُحفظ كاملة بصيغة JSON في SharedPreferences.
/// - الشخصيات الأصلية المحذوفة تُحفظ معرّفاتها فقط، فتبقى بياناتها
///   الأصلية في الكود ويمكن إرجاعها بزر «استعادة الشخصيات الأصلية».
class CustomCharactersService {
  CustomCharactersService({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String _customKey = 'guess_me_custom_characters';
  static const String _deletedBuiltinsKey = 'guess_me_deleted_builtins';

  /// بادئة معرّفات الشخصيات المضافة يدويًا.
  static const String customIdPrefix = 'custom_';

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async =>
      _preferences ?? await SharedPreferences.getInstance();

  /// هل هذه الشخصية مضافة من اللاعبين (وليست أصلية)؟
  static bool isCustom(Character character) =>
      character.id.startsWith(customIdPrefix);

  /// تحميل الشخصيات المضافة يدويًا.
  Future<List<Character>> loadCustom() async {
    final prefs = await _prefs;
    final String? raw = prefs.getString(_customKey);
    if (raw == null || raw.isEmpty) return <Character>[];
    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Character.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return <Character>[];
    } on TypeError {
      return <Character>[];
    }
  }

  /// حفظ قائمة الشخصيات المضافة كاملة.
  Future<bool> _saveCustom(List<Character> list) async {
    final prefs = await _prefs;
    return prefs.setString(
      _customKey,
      jsonEncode(list.map((c) => c.toJson()).toList()),
    );
  }

  /// إضافة شخصية جديدة من اللاعبين.
  Future<void> addCustom(Character character) async {
    final list = await loadCustom();
    list.add(character);
    await _saveCustom(list);
  }

  /// حذف شخصية مضافة نهائيًا.
  Future<void> deleteCustom(String id) async {
    final list = await loadCustom();
    list.removeWhere((c) => c.id == id);
    await _saveCustom(list);
  }

  /// معرّفات الشخصيات الأصلية التي حذفها اللاعبون (مخفية).
  Future<Set<String>> loadDeletedBuiltinIds() async {
    final prefs = await _prefs;
    return (prefs.getStringList(_deletedBuiltinsKey) ?? <String>[]).toSet();
  }

  /// إخفاء شخصية أصلية (حذف قابل للاستعادة).
  Future<void> hideBuiltin(String id) async {
    final prefs = await _prefs;
    final deleted = await loadDeletedBuiltinIds();
    deleted.add(id);
    await prefs.setStringList(_deletedBuiltinsKey, deleted.toList());
  }

  /// استعادة كل الشخصيات الأصلية المحذوفة.
  Future<void> restoreBuiltins() async {
    final prefs = await _prefs;
    await prefs.remove(_deletedBuiltinsKey);
  }

  /// كل الشخصيات المتاحة للعب: الأصلية (بدون المحذوفة) + المضافة.
  Future<List<Character>> loadAllCharacters() async {
    final deleted = await loadDeletedBuiltinIds();
    final custom = await loadCustom();
    return <Character>[
      ...characters.where((c) => !deleted.contains(c.id)),
      ...custom,
    ];
  }

  /// بناء شخصية مضافة من مدخلات اللاعب، مع قيم افتراضية للحقول الفارغة.
  static Character buildCustom({
    required String name,
    required String category,
    String country = '',
    String profession = '',
    String famousWork = '',
    String hint = '',
  }) {
    final cleanName = name.trim();
    final cleanCountry = country.trim();
    final cleanProfession = profession.trim();
    final cleanWork = famousWork.trim();
    final cleanHint = hint.trim();
    return Character(
      id: '$customIdPrefix${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      category: category,
      description: 'شخصية أضافها اللاعبون من تصنيف «$category»',
      country: cleanCountry.isEmpty ? '—' : cleanCountry,
      profession:
          cleanProfession.isEmpty ? 'من تصنيف $category' : cleanProfession,
      famousWork: cleanWork.isEmpty ? '—' : cleanWork,
      hints: <String>[
        if (cleanHint.isNotEmpty) cleanHint,
        'من تصنيف «$category»',
        'شخصية من اختيار اللاعبين أنفسهم',
      ],
    );
  }
}
