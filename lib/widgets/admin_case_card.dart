import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../services/supabase_service.dart';

class AdminCaseCard extends StatelessWidget {
  final Map<String, String> caseData;
  final VoidCallback? onStatusUpdated;

  const AdminCaseCard({
    super.key,
    required this.caseData,
    this.onStatusUpdated,
  });

  Color _statusColor(SaathiColors c, bool isDark, String status) {
    switch (status.toLowerCase()) {
      case 'submitted':
        return isDark ? const Color(0xFF60A5FA) : Colors.blue;
      case 'under review':
        return isDark ? c.warning : Colors.amber.shade800;
      case 'investigation':
        return c.primary;
      case 'resolved':
        return isDark ? c.success : Colors.green.shade700;
      case 'closed':
        return c.textMuted;
      default:
        return c.primary;
    }
  }

  Color _priorityColor(SaathiColors c, bool isDark, String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return c.danger;
      case 'MEDIUM':
        return isDark ? c.warning : Colors.amber.shade800;
      case 'LOW':
        return c.primary;
      default:
        return c.textSecondary;
    }
  }

  void _openStatusUpdateSheet(BuildContext context) {
    final currentStatus = caseData['status'] ?? 'Submitted';
    final caseId = caseData['id'] ?? '';
    final isUrdu = AppState.isUrdu.value;

    String selectedStatus = currentStatus;
    final remarksController = TextEditingController(text: caseData['remark'] ?? '');

    final availableStatuses = [
      'Submitted',
      'Under Review',
      'Investigation',
      'Resolved',
      'Closed',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.of(context).surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final c = AppColors.of(ctx);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? 'کیس کی کارروائی / اسٹیٹس' : 'Case Review & Status',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              caseId,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: Icon(Icons.close, color: c.textPrimary),
                        ),
                      ],
                    ),
                    Divider(height: 24, color: c.border),
                    Text(
                      isUrdu ? 'مرحلہ منتخب کریں:' : 'Update Case Stage:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: availableStatuses.map((st) {
                        final isSel = selectedStatus == st;
                        return ChoiceChip(
                          label: Text(st),
                          selected: isSel,
                          selectedColor: c.primary,
                          backgroundColor: c.softTealSurface,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : c.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              selectedStatus = st;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      AppText.of(context, 'committee_remarks'),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: remarksController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: isUrdu
                            ? 'کمیٹی کے فیصلوں، پیشی کی تاریخ یا کارروائی کی تفصیل لکھیں...'
                            : 'Enter hearing dates, investigation findings or remarks...',
                        hintStyle: TextStyle(fontSize: 12, color: c.textMuted),
                        filled: true,
                        fillColor: c.softTealSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: c.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: c.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          SupabaseService.updateCaseStatus(
                            caseId,
                            selectedStatus,
                            remark: remarksController.text,
                          );
                          Navigator.pop(ctx);
                          onStatusUpdated?.call();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: c.deepTeal,
                              content: Text(
                                isUrdu
                                    ? '$caseId کا اسٹیٹس تبدیل ہو کر "$selectedStatus" ہو گیا ہے۔'
                                    : '$caseId status updated to "$selectedStatus".',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(AppText.of(context, 'update_status_btn')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = AppColors.isDarkContext(context);
    final id = caseData['id'] ?? '';
    final type = caseData['type'] ?? '';
    final student = caseData['student'] ?? 'Confidential Student';
    final status = caseData['status'] ?? 'Submitted';
    final priority = caseData['priority'] ?? 'MEDIUM';
    final date = caseData['date'] ?? '';
    final location = caseData['location'] ?? '';
    final description = caseData['description'] ?? '';
    final remark = caseData['remark'];

    final statColor = _statusColor(c, isDark, status);
    final priColor = _priorityColor(c, isDark, priority);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: ID + Priority + Status Badges
          Row(
            children: [
              Text(
                id,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: c.primary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: priColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  priority,
                  style: TextStyle(
                    color: priColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: statColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Incident Type
          Text(
            type,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),

          // Student Complainant
          Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 14, color: c.textMuted),
              const SizedBox(width: 4),
              Text(
                student,
                style: TextStyle(fontSize: 12, color: c.textSecondary, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Date & Location
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 13, color: c.textMuted),
              const SizedBox(width: 4),
              Text(date, style: TextStyle(fontSize: 11, color: c.textMuted)),
              const SizedBox(width: 12),
              Icon(Icons.location_on_outlined, size: 13, color: c.textMuted),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  location,
                  style: TextStyle(fontSize: 11, color: c.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Description preview
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: c.textSecondary, height: 1.3),
          ),

          // Remarks if any
          if (remark != null && remark.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.softTealSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note_alt_outlined, size: 14, color: c.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Committee: $remark',
                      style: TextStyle(fontSize: 11, color: c.textPrimary, fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 8),

          // Action button
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _openStatusUpdateSheet(context),
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: Text(
                AppText.of(context, 'review_update_status'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              style: TextButton.styleFrom(
                foregroundColor: c.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
