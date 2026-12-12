import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/categories.dart';
import '../models/character.dart';
import '../services/custom_characters_service.dart';
import '../widgets/glass.dart';
import '../widgets/issa_logo.dart';

/// شاشة «الشخصيات»: بحث، فلترة بالتصنيف، إضافة شخصيات من عند
/// اللاعبين وتصنيفها، وحذف أي شخصية (المضافة تُحذف نهائيًا،
/// والأصلية تُخفى ويمكن استعادتها).
class CharactersScreen extends StatefulWidget {
  const CharactersScreen({super.key});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  final CustomCharactersService _service = CustomCharactersService();
  final TextEditingController _searchController = TextEditingController();

  List<Character> _all = <Character>[];
  Set<String> _deletedBuiltins = <String>{};
  String _query = '';
  String? _categoryFilter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final all = await _service.loadAllCharacters();
    final deleted = await _service.loadDeletedBuiltinIds();
    if (!mounted) return;
    setState(() {
      _all = all;
      _deletedBuiltins = deleted;
      _loading = false;
    });
  }

  List<Character> get _visible {
    final q = _query.trim();
    return _all.where((c) {
      if (_categoryFilter != null && c.category != _categoryFilter) {
        return false;
      }
      if (q.isNotEmpty && !c.name.contains(q)) return false;
      return true;
    }).toList();
  }

  String _emojiFor(String name) {
    for (final info in categories) {
      if (info.name == name) return info.emoji;
    }
    return '🎭';
  }

  Future<void> _confirmDelete(Character character) async {
    final custom = CustomCharactersService.isCustom(character);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الشخصية؟'),
        content: Text(
          custom
              ? 'سيُحذف «${character.name}» نهائيًا من شخصياتكم المضافة.'
              : 'سيُخفى «${character.name}» من اللعبة، ويمكنك استعادة '
                  'الشخصيات الأصلية لاحقًا من زر الاستعادة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف',
                style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (custom) {
      await _service.deleteCustom(character.id);
    } else {
      await _service.hideBuiltin(character.id);
    }
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('حُذفت «${character.name}»')),
    );
  }

  Future<void> _restoreBuiltins() async {
    await _service.restoreBuiltins();
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('رجعت كل الشخصيات الأصلية')),
    );
  }

  Future<void> _showAddDialog() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => _AddCharacterDialog(service: _service),
    );
    if (added == true) {
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أُضيفت الشخصية بنجاح 🎉')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('الشخصيات'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: AppTheme.gold,
        foregroundColor: AppTheme.ink,
        icon: const Icon(Icons.add),
        label: const Text('إضافة شخصية',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: GlassBackground(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText: 'ابحث عن شخصية بالاسم…',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      children: [
                        ChoiceChip(
                          label: const Text('الكل'),
                          selected: _categoryFilter == null,
                          onSelected: (_) =>
                              setState(() => _categoryFilter = null),
                        ),
                        const SizedBox(width: 8),
                        for (final info in categories) ...[
                          ChoiceChip(
                            label: Text('${info.emoji} ${info.name}'),
                            selected: _categoryFilter == info.name,
                            onSelected: (selected) => setState(() =>
                                _categoryFilter =
                                    selected ? info.name : null),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                    child: Row(
                      children: [
                        Text(
                          '${visible.length} شخصية',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppTheme.accent(context)),
                        ),
                        const Spacer(),
                        if (_deletedBuiltins.isNotEmpty)
                          TextButton.icon(
                            onPressed: _restoreBuiltins,
                            icon: const Icon(Icons.restore, size: 18),
                            label: const Text('استعادة الشخصيات الأصلية'),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: visible.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Text(
                                'لا توجد شخصيات مطابقة.\n'
                                'جرّب بحثًا آخر، أو أضف شخصية جديدة من عندك!',
                                textAlign: TextAlign.center,
                                style:
                                    Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(18, 4, 18, 96),
                            itemCount: visible.length,
                            itemBuilder: (context, index) {
                              final character = visible[index];
                              final custom =
                                  CustomCharactersService.isCustom(
                                      character);
                              return Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 10),
                                child: GlassCard(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  child: Row(
                                    children: [
                                      Text(
                                        _emojiFor(character.category),
                                        style:
                                            const TextStyle(fontSize: 26),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              character.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              custom
                                                  ? '${character.category} • مضافة من عندكم'
                                                  : character.category,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'حذف الشخصية',
                                        onPressed: () =>
                                            _confirmDelete(character),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: AppTheme.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// نافذة إضافة شخصية جديدة: الاسم والتصنيف أساسيان،
/// وباقي الحقول اختيارية (تُملأ افتراضيًا إن تُركت فارغة).
class _AddCharacterDialog extends StatefulWidget {
  const _AddCharacterDialog({required this.service});

  final CustomCharactersService service;

  @override
  State<_AddCharacterDialog> createState() => _AddCharacterDialogState();
}

class _AddCharacterDialogState extends State<_AddCharacterDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _professionController =
      TextEditingController();
  final TextEditingController _workController = TextEditingController();
  final TextEditingController _hintController = TextEditingController();
  String _category = categoryNames.first;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _countryController.dispose();
    _professionController.dispose();
    _workController.dispose();
    _hintController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسم الشخصية أولًا');
      return;
    }
    // منع تكرار نفس الاسم في نفس التصنيف.
    final all = await widget.service.loadAllCharacters();
    final exists = all.any(
        (c) => c.name.trim() == name && c.category == _category);
    if (exists) {
      if (!mounted) return;
      setState(() => _error = 'هذه الشخصية موجودة أصلًا في هذا التصنيف');
      return;
    }
    await widget.service.addCustom(
      CustomCharactersService.buildCustom(
        name: name,
        category: _category,
        country: _countryController.text,
        profession: _professionController.text,
        famousWork: _workController.text,
        hint: _hintController.text,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إضافة شخصية جديدة'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'اسم الشخصية *',
                hintText: 'مثال: جدي أبو أحمد',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'التصنيف',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final info in categories)
                  ChoiceChip(
                    label: Text('${info.emoji} ${info.name}'),
                    selected: _category == info.name,
                    onSelected: (_) =>
                        setState(() => _category = info.name),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _countryController,
              decoration: const InputDecoration(
                labelText: 'الدولة (اختياري)',
                prefixIcon: Icon(Icons.public),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _professionController,
              decoration: const InputDecoration(
                labelText: 'المهنة (اختياري)',
                prefixIcon: Icon(Icons.work_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _workController,
              decoration: const InputDecoration(
                labelText: 'أشهر عمل (اختياري)',
                prefixIcon: Icon(Icons.star_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _hintController,
              decoration: const InputDecoration(
                labelText: 'تلميح يساعد في التخمين (اختياري)',
                prefixIcon: Icon(Icons.lightbulb_outline),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppTheme.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(120, 48),
          ),
          child: const Text('إضافة'),
        ),
      ],
    );
  }
}
