import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import 'evidence_vault_screen.dart';

class CaseTimelineEntry {
  final String status;
  final String date;
  final String note;

  const CaseTimelineEntry({required this.status, required this.date, required this.note});
}

class CaseDetailsScreen extends StatelessWidget {
  final String caseId;
  final String type;
  final String date;
  final String location;
  final String description;
  final String priority;
  final String status;
  final int attachmentsCount;
  final String? remark;
  final String? updatedAt;

  const CaseDetailsScreen({
    super.key,
    required this.caseId,
    required this.type,
    required this.date,
    required this.location,
    required this.description,
    required this.priority,
    required this.status,
    this.attachmentsCount = 0,
    this.remark,
    this.updatedAt,
  });

  List<CaseTimelineEntry> get timeline {
    final entries = <CaseTimelineEntry>[
      CaseTimelineEntry(
        status: 'Submitted',
        date: date,
        note: 'Complaint received and assigned a case ID.',
      ),
    ];
    if (status != 'Submitted') {
      entries.add(
        CaseTimelineEntry(
          status: status,
          date: (updatedAt != null && updatedAt!.isNotEmpty) ? updatedAt! : date,
          note: (remark != null && remark!.isNotEmpty)
              ? remark!
              : 'Case moved to $status by the committee.',
        ),
      );
    }
    return entries;
  }

  Color _statusColor(SaathiColors c) {
    switch (status) {
      case 'Resolved':
        return c.success;
      case 'Closed':
        return c.textMuted;
      default:
        return c.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.listenable,
      builder: (context, _) {
        final c = AppColors.of(context);
        return Scaffold(
          backgroundColor: c.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [c.headerGradientStart, c.headerGradientEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const SizedBox(width: 4),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(caseId, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text(AppText.of(context, 'case_details'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(type, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: c.softTealSurface, borderRadius: BorderRadius.circular(20)),
                              child: Text(status, style: TextStyle(fontSize: 11, color: _statusColor(c), fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _infoRow(c, Icons.calendar_today_outlined, date),
                        _infoRow(c, Icons.location_on_outlined, location),
                        _infoRow(c, Icons.priority_high_rounded, '$priority priority'),
                        Divider(height: 24, color: c.border),
                        Text(AppText.of(context, 'description'), style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                        const SizedBox(height: 6),
                        Text(description, style: TextStyle(fontSize: 13, color: c.textSecondary)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppText.of(context, 'evidence'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const EvidenceVaultScreen()));
                        },
                        child: Text(AppText.of(context, 'view_all'), style: TextStyle(color: c.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: c.softTealSurface, borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.folder_special_outlined, color: c.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('$attachmentsCount ${AppText.of(context, 'files_linked')}', style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                        ),
                        Icon(Icons.chevron_right, color: c.textMuted),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text(AppText.of(context, 'case_timeline'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      children: List.generate(timeline.length, (index) {
                        final entry = timeline[index];
                        final isLast = index == timeline.length - 1;
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isLast ? c.primary : c.border,
                                      border: Border.all(color: c.primary, width: isLast ? 0 : 2),
                                    ),
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: Container(width: 2, color: c.border),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(entry.status, style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                                      Text(entry.date, style: TextStyle(fontSize: 11, color: c.textMuted)),
                                      const SizedBox(height: 4),
                                      Text(entry.note, style: TextStyle(fontSize: 12, color: c.textSecondary)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(SaathiColors c, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.textMuted),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 13, color: c.textSecondary)),
        ],
      ),
    );
  }
}
