// lib/features/phase2/widgets/selection_row.dart
import 'package:flutter/material.dart';
import '../../../core/theme/tokens.dart';
import 'selection_card.dart';

class SelectionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final bool selected;
  final VoidCallback onTap;

  const SelectionRow({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: selectionDecoration(selected),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Tk.purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Tk.purple, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Ts.cardTitle),
              if (sub != null) Text(sub!, style: Ts.hint),
            ]),
          ),
          const SizedBox(width: 8),
          SelectTick(selected),
        ]),
      ),
    );
  }
}
