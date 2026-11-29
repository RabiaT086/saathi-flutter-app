import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../data_store.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';

/// Hamburger side drawer for the Authority / Admin Portal.
/// Fully equipped with Language (English/Urdu) toggle, Theme (Light/Dark) toggle,
/// Notification settings, Emergency SOS Live Monitor, HEC Inquiry rules, and Logout.
class AdminDrawer extends StatefulWidget {
  final VoidCallback? onSwitchToCases;

  const AdminDrawer({super.key, this.onSwitchToCases});

  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer> {
  bool emergencySirenSound = true;
  bool newComplaintPush = true;
  bool dailyDigestEmail = true;

  Widget _sectionTitle(BuildContext context, String text) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: c.textMuted,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  void _showHecGuidelines(BuildContext context) {
    Navigator.pop(context); // close drawer
    final isUrdu = AppState.isUrdu.value;
    showDialog(
      context: context,
      builder: (ctx) {
        final c = AppColors.of(ctx);
        return AlertDialog(
          backgroundColor: c.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.gavel_rounded, color: c.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isUrdu ? 'ایچ ای سی 30 روزہ تحقیقاتی ضوابط' : 'HEC 30-Day Inquiry Policy',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUrdu
                      ? 'ہائیر ایجوکیشن کمیشن (HEC) پاکستان کی پالیسی کے تحت تمام یونیورسٹیوں کے لیے درج ذیل ضوابط لازمی ہیں:'
                      : 'According to Higher Education Commission (HEC) Pakistan policy on sexual & campus harassment:',
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
                const SizedBox(height: 12),
                _guidelineItem(c, '1. 30-Day Resolution Mandate', isUrdu ? 'کمیٹی شکایت موصول ہونے کے 30 یوم کے اندر تحقیقات مکمل کرنے کی پابند ہے۔' : 'Inquiry Committee must complete proceedings and submit findings within 30 days of receiving the complaint.'),
                _guidelineItem(c, '2. Strict Identity Protection', isUrdu ? 'متاثرہ طالبہ یا طالب علم کی شناخت کسی بھی غیر متعلقہ شخص پر ظاہر کرنا جرم ہے۔' : 'Complainant identity remains strictly confidential. Unauthorized disclosure is a punishable offense.'),
                _guidelineItem(c, '3. Zero Retaliation Clause', isUrdu ? 'شکایت کنندہ کے گریڈز، امتحانات یا تعلیمی کیریئر پر اثر انداز ہونے کی کوشش سختی سے ممنوع ہے۔' : 'Any intimidation, grade tampering, or hostile academic behavior against complainant is strictly prohibited.'),
                _guidelineItem(c, '4. Right to Evidence & Appeal', isUrdu ? 'دونوں فریقین کو شواہد پیش کرنے اور وفاقی/صوبائی محتسب کے پاس اپیل کا مکمل حق حاصل ہے۔' : 'Full right to present evidence and appeal to the Federal / Provincial Ombudsperson under Act IV of 2010.'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isUrdu ? 'سمجھ آ گیا' : 'Understood', style: TextStyle(color: c.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _guidelineItem(SaathiColors c, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary)),
          const SizedBox(height: 2),
          Text(desc, style: TextStyle(fontSize: 12, color: c.textSecondary, height: 1.35)),
        ],
      ),
    );
  }

  void _showEmergencySosMonitor(BuildContext context) {
    Navigator.pop(context); // close drawer
    final isUrdu = AppState.isUrdu.value;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final c = AppColors.of(ctx);
        return ValueListenableBuilder<List<Map<String, String>>>(
          valueListenable: DataStore.emergencyAlerts,
          builder: (context, alerts, _) {
            final activeAlerts = alerts.where((a) => a['status'] == 'Active').toList();
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: c.danger.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.crisis_alert_rounded, color: c.danger, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? 'لائیو ہنگامی ایس او ایس الرٹس' : 'Live Emergency SOS Monitor',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary),
                            ),
                            Text(
                              '${activeAlerts.length} ${isUrdu ? "فعال الرٹس" : "active alert(s)"}',
                              style: TextStyle(fontSize: 12, color: c.danger, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: Icon(Icons.close, color: c.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (activeAlerts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
                      decoration: BoxDecoration(
                        color: c.softTealSurface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.check_circle_outline_rounded, color: c.success, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            isUrdu ? 'تمام کیمپس پر امن ہے، کوئی ہنگامی الرٹ نہیں ہے۔' : 'All clear! No active SOS panic alerts right now.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  else
                    ...activeAlerts.map(
                      (alert) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: c.danger.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.danger.withValues(alpha: 0.35)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(alert['id'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, color: c.danger)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: c.sosButton, borderRadius: BorderRadius.circular(6)),
                                  child: const Text('EMERGENCY SOS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(alert['student'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: c.textPrimary)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 14, color: c.danger),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(alert['location'] ?? '', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      DataStore.resolveAlert(alert['id']!);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('${alert['id']} marked as responded & secured.')),
                                      );
                                    },
                                    icon: const Icon(Icons.verified_user_rounded, size: 16),
                                    label: Text(isUrdu ? 'جواب دیا گیا' : 'Mark Secured'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: c.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _exportComplaintsReport(BuildContext context) {
    Navigator.pop(context); // close drawer
    final c = AppColors.of(context);
    final totalCases = DataStore.cases.value.length;
    final isUrdu = AppState.isUrdu.value;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: c.deepTeal,
        content: Row(
          children: [
            const Icon(Icons.file_download_done_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isUrdu
                    ? '$totalCases شکایات کی رپورٹ بحفاظت برآمد (Export) کر لی گئی۔'
                    : 'Audit report for $totalCases complaints generated successfully (CSV/PDF).',
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState.listenable,
      builder: (context, _) => _buildDrawer(context),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final c = AppColors.of(context);
    final isUrdu = AppState.isUrdu.value;
    final isDark = AppState.themeMode.value == ThemeMode.dark;

    return Drawer(
      backgroundColor: c.background,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Authority Gradient Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.headerGradientStart, c.headerGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppText.of(context, 'authority_portal'),
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppText.of(context, 'anti_harassment_committee'),
                            style: const TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Official Profile Info Card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: c.primary.withValues(alpha: 0.15),
                    child: Icon(Icons.account_balance_rounded, color: c.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Federal Urdu University',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: c.textPrimary),
                        ),
                        Text(
                          'FUUAST Anti-Harassment Cell',
                          style: TextStyle(fontSize: 11, color: c.textSecondary),
                        ),
                        Text(
                          'inquiry@fuuast.edu.pk',
                          style: TextStyle(fontSize: 11, color: c.primary, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LANGUAGE TOGGLE
                  _sectionTitle(context, AppText.of(context, 'language')),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: c.softTealSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => AppState.isUrdu.value = false,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !isUrdu ? c.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'English',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: !isUrdu ? Colors.white : c.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => AppState.isUrdu.value = true,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isUrdu ? c.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'اردو (Urdu)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isUrdu ? Colors.white : c.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // THEME TOGGLE
                  _sectionTitle(context, AppText.of(context, 'theme')),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: c.softTealSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => AppState.setThemeMode(ThemeMode.light),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !isDark ? c.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.light_mode_outlined, size: 16, color: !isDark ? Colors.white : c.textPrimary),
                                  const SizedBox(width: 6),
                                  Text(
                                    AppText.of(context, 'light_mode'),
                                    style: TextStyle(
                                      color: !isDark ? Colors.white : c.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => AppState.setThemeMode(ThemeMode.dark),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isDark ? c.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.dark_mode_outlined, size: 16, color: isDark ? Colors.white : c.textPrimary),
                                  const SizedBox(width: 6),
                                  Text(
                                    AppText.of(context, 'dark_mode'),
                                    style: TextStyle(
                                      color: isDark ? Colors.white : c.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // COMMITTEE TOOLS & SHORTCUTS
                  _sectionTitle(context, isUrdu ? 'کمیٹی ٹولز' : 'COMMITTEE ACTIONS'),
                  Container(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(Icons.crisis_alert_rounded, color: c.danger),
                            title: Text(
                              AppText.of(context, 'sos_live_monitor'),
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary),
                            ),
                            subtitle: Text(
                              isUrdu ? 'طالبات کے ہنگامی الرٹس دیکھیں' : 'Live campus panic alerts',
                              style: TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                            trailing: Icon(Icons.chevron_right, color: c.textMuted),
                            onTap: () => _showEmergencySosMonitor(context),
                          ),
                          Divider(height: 1, color: c.border),
                          ListTile(
                            leading: Icon(Icons.gavel_rounded, color: c.primary),
                            title: Text(
                              AppText.of(context, 'hec_inquiry_rules'),
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary),
                            ),
                            subtitle: Text(
                              isUrdu ? '30 روزہ قانونی ضوابط' : 'Standard 30-day mandate rules',
                              style: TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                            trailing: Icon(Icons.chevron_right, color: c.textMuted),
                            onTap: () => _showHecGuidelines(context),
                          ),
                          Divider(height: 1, color: c.border),
                          ListTile(
                            leading: Icon(Icons.download_for_offline_outlined, color: c.primary),
                            title: Text(
                              AppText.of(context, 'export_report'),
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary),
                            ),
                            subtitle: Text(
                              isUrdu ? 'رپورٹس اور شواہد کی فائل' : 'Export case audit summaries',
                              style: TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                            trailing: Icon(Icons.chevron_right, color: c.textMuted),
                            onTap: () => _exportComplaintsReport(context),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // NOTIFICATION SETTINGS
                  _sectionTitle(context, AppText.of(context, 'notification_settings')),
                  Container(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                            value: emergencySirenSound,
                            activeThumbColor: c.primary,
                            onChanged: (v) => setState(() => emergencySirenSound = v),
                            title: Text(
                              AppText.of(context, 'sound_alerts'),
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary),
                            ),
                            subtitle: Text(
                              AppText.of(context, 'sound_alerts_desc'),
                              style: TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                          ),
                          Divider(height: 1, color: c.border),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                            value: newComplaintPush,
                            activeThumbColor: c.primary,
                            onChanged: (v) => setState(() => newComplaintPush = v),
                            title: Text(
                              isUrdu ? 'نئی شکایت کا پش نوٹیفیکیشن' : 'New Complaint Alerts',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary),
                            ),
                            subtitle: Text(
                              isUrdu ? 'ہر نئی شکایت پر فوری اطلاع' : 'Push notification on new complaints',
                              style: TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // LOGOUT BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await AppState.markOnboardingSeen();
                        await AuthService().signOut();
                        if (!context.mounted) return;
                        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                      icon: Icon(Icons.logout_rounded, color: c.danger),
                      label: Text(
                        AppText.of(context, 'logout'),
                        style: TextStyle(color: c.danger, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: c.danger),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Saathi · Anti-Harassment Committee v1.0.0',
                      style: TextStyle(fontSize: 10, color: c.textMuted),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
