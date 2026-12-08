import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReviewSection extends StatelessWidget {
  final String title;
  final VoidCallback? onEdit;
  final Widget child;
  final IconData icon;
  const ReviewSection({super.key, required this.title, this.onEdit, required this.child, this.icon = Icons.info_outline});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE0E0E5))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: const Color(0xFF0A0A0A), size: 21), const SizedBox(width: 10), Expanded(child: Text(title, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF0A0A0A)))), if (onEdit != null) TextButton(onPressed: onEdit, child: Text('Edit', style: TextStyle(fontFamily: 'PlusJakartaSans', color: const Color(0xFF0A0A0A), fontWeight: FontWeight.w500)))]),
      const SizedBox(height: 6), child,
    ]),
  );
}
