import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CaseCard extends StatelessWidget {
  final String caseId;
  final String type;
  final String date;
  final String status;

  const CaseCard({
    super.key,
    required this.caseId,
    required this.type,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caseId, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
          const SizedBox(height: 12),
          Text(type, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: c.textPrimary)),
          const SizedBox(height: 8),
          Text(date, style: TextStyle(color: c.textMuted)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: c.softTealSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(color: c.primary, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              child: const Text('View Case Details'),
            ),
          ),
        ],
      ),
    );
  }
}
