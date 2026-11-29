import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmergencyInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmergencyInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: c.primary, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(fontSize: 13, color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
