import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/medicine.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onToggle;

  const MedicineCard({
    super.key,
    required this.medicine,
    this.onTap,
    this.onDelete,
    this.onToggle,
  });

  IconData _getTimeIcon() {
    if (medicine.hour >= 5 && medicine.hour < 12) {
      return Icons.wb_sunny_outlined;
    } else if (medicine.hour >= 12 && medicine.hour < 17) {
      return Icons.wb_sunny;
    } else if (medicine.hour >= 17 && medicine.hour < 21) {
      return Icons.wb_twilight;
    } else {
      return Icons.nightlight_round;
    }
  }

  Color _getTimeColor() {
    if (medicine.hour >= 5 && medicine.hour < 12) {
      return AppColors.accent;
    } else if (medicine.hour >= 12 && medicine.hour < 17) {
      return AppColors.accentDark;
    } else if (medicine.hour >= 17 && medicine.hour < 21) {
      return AppColors.primaryLight;
    } else {
      return AppColors.primaryDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(medicine.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Delete Medicine'),
            content: Text(
              'Are you sure you want to delete "${medicine.name}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => onDelete?.call(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 28,
        ),
      ),
      child: Card(
        elevation: medicine.isActive ? 3 : 1,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: medicine.isActive
                ? AppColors.primary.withValues(alpha: 0.3)
                : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Opacity(
            opacity: medicine.isActive ? 1.0 : 0.6,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Time indicator
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getTimeColor().withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getTimeIcon(),
                          color: _getTimeColor(),
                          size: 24,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          medicine.formattedTime,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _getTimeColor(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Medicine details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            decoration: medicine.isActive
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.medication_outlined,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                medicine.dosage,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (medicine.notes != null &&
                            medicine.notes!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.note_outlined,
                                size: 14,
                                color: AppColors.textLight,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  medicine.notes!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textLight,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Toggle switch
                  Switch(
                    value: medicine.isActive,
                    onChanged: onToggle,
                    activeColor: AppColors.primary,
                    activeTrackColor: AppColors.primaryLight.withValues(alpha: 0.5),
                    inactiveThumbColor: Colors.grey.shade400,
                    inactiveTrackColor: Colors.grey.shade300,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
