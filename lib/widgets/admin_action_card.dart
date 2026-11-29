import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AdminActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const AdminActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.softTealSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: c.primary),
          ),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(color: c.textSecondary),
          ),
          trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: c.textMuted),
        ),
      ),
    );
  }
}
