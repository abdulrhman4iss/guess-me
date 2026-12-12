import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/character.dart';
import 'glass.dart';

/// بطاقة الشخصية الكبيرة الواضحة.
///
/// تُعرض للفريق (وليس للّاعب المخمّن الذي يضع الهاتف على جبهته).
/// التلميحات تظهر تدريجيًا حسب [revealedHints]:
/// 0 = بلا تلميحات، 1 = الدولة، 2 = + المهنة، 3 = + العمل المشهور.
class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    required this.character,
    this.revealedHints = 0,
    this.styleLabel,
  });

  final Character character;
  final int revealedHints;
  final String? styleLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      width: double.infinity,
      gold: true,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (styleLabel != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.orange.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: AppTheme.orange.withValues(alpha: 0.5)),
              ),
              child: Text(
                styleLabel!,
                style: const TextStyle(
                  color: AppTheme.orangeSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          if (styleLabel != null) const SizedBox(height: 14),
          Text(
            character.name,
            textAlign: TextAlign.center,
            style: textTheme.displayMedium?.copyWith(
              color: AppTheme.accent(context),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Chip(
            label: Text(character.category),
            avatar: const Icon(Icons.category_outlined, size: 18),
            visualDensity: VisualDensity.compact,
          ),
          if (character.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              character.description,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          ],
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 6),
          _HintRow(
            icon: Icons.public,
            label: 'الدولة',
            value: character.country,
            revealed: revealedHints >= 1,
          ),
          _HintRow(
            icon: Icons.work_outline,
            label: 'المهنة',
            value: character.profession,
            revealed: revealedHints >= 2,
          ),
          _HintRow(
            icon: Icons.star_outline,
            label: 'العمل المشهور',
            value: character.famousWork,
            revealed: revealedHints >= 3,
          ),
        ],
      ),
    );
  }
}

class _HintRow extends StatelessWidget {
  const _HintRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.revealed,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: revealed
                  ? AppTheme.gold.withValues(alpha: 0.18)
                  : (dark ? Colors.white10 : Colors.black12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              revealed ? icon : Icons.lock_outline,
              size: 20,
              color: revealed
                  ? AppTheme.accent(context)
                  : (dark ? Colors.white38 : Colors.black38),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: dark ? Colors.white70 : Colors.black54,
                ),
          ),
          Expanded(
            child: Text(
              revealed && value.isNotEmpty ? value : '؟؟؟',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight:
                        revealed ? FontWeight.w800 : FontWeight.w400,
                    color: revealed
                        ? null
                        : (dark ? Colors.white38 : Colors.black38),
                  ),
            ),
          ),
          if (revealed)
            const Icon(Icons.check_circle,
                size: 20, color: AppTheme.gold),
        ],
      ),
    );
  }
}
