import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Placeholder for alert history list (populated from MessageRepository)
class AlertHistoryList extends StatelessWidget {
  const AlertHistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _AlertHistoryTile(index: index),
    );
  }
}

class _AlertHistoryTile extends StatelessWidget {
  final int index;
  const _AlertHistoryTile({required this.index});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final priorities = [
      MedMeshPriority.sos,
      MedMeshPriority.critical,
      MedMeshPriority.normal,
    ];
    final p = priorities[index];
    final color = _priorityColor(p);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              p.name.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alert #${100 + index}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${index + 1} hops • Queued',
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
  }

  Color _priorityColor(MedMeshPriority p) => switch (p) {
        MedMeshPriority.sos => const Color(0xFFFF4757),
        MedMeshPriority.critical => const Color(0xFFFF6B35),
        MedMeshPriority.high => const Color(0xFFFFA502),
        MedMeshPriority.medium => const Color(0xFF2ED573),
        MedMeshPriority.normal => const Color(0xFF70A1FF),
        MedMeshPriority.low => const Color(0xFF747D8C),
      };
}
