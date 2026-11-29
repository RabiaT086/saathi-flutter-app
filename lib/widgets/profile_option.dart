import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: onTap,
          leading: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: c.primary),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
          trailing: Icon(icon, color: c.primary),
        ),
      ),
    );
  }
}
