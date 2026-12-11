/// معلومات تصنيف واحد: اسمه والأيقونة (emoji) التي تمثّله في الواجهة.
class CategoryInfo {
  const CategoryInfo({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

/// التصنيفات الـ14 المعتمدة في اللعبة.
/// يجب أن تطابق أسماء التصنيفات المستخدمة في [characters] تمامًا.
const List<CategoryInfo> categories = <CategoryInfo>[
  CategoryInfo(name: 'مشاهير عرب', emoji: '🌟'),
  CategoryInfo(name: 'مشاهير عالميون', emoji: '🌍'),
  CategoryInfo(name: 'لاعبو كرة', emoji: '⚽'),
  CategoryInfo(name: 'كرتون', emoji: '🎨'),
  CategoryInfo(name: 'أفلام ومسلسلات', emoji: '🎬'),
  CategoryInfo(name: 'حيوانات', emoji: '🦁'),
  CategoryInfo(name: 'مهن', emoji: '💼'),
  CategoryInfo(name: 'أكل وشرب', emoji: '🍔'),
  CategoryInfo(name: 'شخصيات تاريخية', emoji: '🏛️'),
  CategoryInfo(name: 'دول ومدن', emoji: '🗺️'),
  CategoryInfo(name: 'شخصيات مضحكة', emoji: '😂'),
  CategoryInfo(name: 'شخصيات صعبة', emoji: '🧠'),
  CategoryInfo(name: 'يمنية وعربية', emoji: '🇾🇪'),
  CategoryInfo(name: 'مختلط', emoji: '🎲'),
];

/// أسماء التصنيفات فقط، للاستخدام في الفلاتر والإعدادات.
const List<String> categoryNames = <String>[
  'مشاهير عرب',
  'مشاهير عالميون',
  'لاعبو كرة',
  'كرتون',
  'أفلام ومسلسلات',
  'حيوانات',
  'مهن',
  'أكل وشرب',
  'شخصيات تاريخية',
  'دول ومدن',
  'شخصيات مضحكة',
  'شخصيات صعبة',
  'يمنية وعربية',
  'مختلط',
];
