import 'package:flutter/material.dart';

/// Komponen UI untuk menampilkan status fasilitas individual kos (T11).
///
/// Menampilkan ikon, nama fasilitas, dan penanda visual aktif (tersedia)
/// maupun tidak aktif (tidak tersedia).
class FacilityItemWidget extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isAvailable;

  const FacilityItemWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final backgroundColor = isAvailable
        ? theme.colorScheme.primaryContainer.withAlpha(80)
        : Colors.grey.shade100;
    final iconColor = isAvailable
        ? theme.colorScheme.primary
        : Colors.grey.shade400;
    final textColor = isAvailable
        ? theme.colorScheme.onSurface
        : Colors.grey.shade500;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isAvailable
              ? theme.colorScheme.primary.withAlpha(60)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: iconColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: textColor,
                fontWeight: isAvailable ? FontWeight.w600 : FontWeight.normal,
                decoration: isAvailable ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            isAvailable ? Icons.check_circle_rounded : Icons.cancel_outlined,
            size: 16,
            color: isAvailable ? Colors.green.shade600 : Colors.grey.shade400,
          ),
        ],
      ),
    );
  }
}
