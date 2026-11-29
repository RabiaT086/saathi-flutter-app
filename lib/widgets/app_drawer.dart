import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../services/auth_service.dart';
import '../screens/info_page_screen.dart';
import '../screens/login_screen.dart';

/// Real sliding sidebar (Flutter's Drawer already closes on outside tap
/// and supports swipe-to-close). Holds Language, Theme, Notification
/// settings, Permissions and More links -- reached via the hamburger icon.
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  bool pushNotifications = true;
  bool caseUpdateEmails = false;

  Widget _sectionTitle(BuildContext context, String text) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.textMuted, letterSpacing: 1)),
    );
  }

  Widget _permissionRow(BuildContext context, IconData icon, String title, String subtitle) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: c.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: c.textMuted)),
              ],
            ),
          ),
          CircleAvatar(radius: 5, backgroundColor: c.success),
        ],
      ),
    );
  }

  Widget _linkRow(BuildContext context, IconData icon, String title, String content) {
    final c = AppColors.of(context);
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: c.primary),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
        trailing: Icon(Icons.chevron_right, color: c.textMuted),
        onTap: () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (context) => InfoPageScreen(title: title, content: content)));
        },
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c.headerGradientStart, c.headerGradientEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Saathi', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Your campus safety companion', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, AppText.of(context, 'language')),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: c.softTealSurface, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              AppState.isUrdu.value = false;
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(color: !isUrdu ? c.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                              child: Text('English', textAlign: TextAlign.center, style: TextStyle(color: !isUrdu ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              AppState.isUrdu.value = true;
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(color: isUrdu ? c.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                              child: Text('اردو (Urdu)', textAlign: TextAlign.center, style: TextStyle(color: isUrdu ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  _sectionTitle(context, AppText.of(context, 'theme')),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: c.softTealSurface, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              AppState.setThemeMode(ThemeMode.light);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(color: !isDark ? c.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.light_mode_outlined, size: 16, color: !isDark ? Colors.white : c.textPrimary),
                                  const SizedBox(width: 6),
                                  Text(AppText.of(context, 'light_mode'), style: TextStyle(color: !isDark ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              AppState.setThemeMode(ThemeMode.dark);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(color: isDark ? c.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.dark_mode_outlined, size: 16, color: isDark ? Colors.white : c.textPrimary),
                                  const SizedBox(width: 6),
                                  Text(AppText.of(context, 'dark_mode'), style: TextStyle(color: isDark ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  _sectionTitle(context, AppText.of(context, 'notification_settings')),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: pushNotifications,
                            activeThumbColor: c.primary,
                            onChanged: (v) => setState(() => pushNotifications = v),
                            title: Text(AppText.of(context, 'push_notifications'), style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                            subtitle: Text(AppText.of(context, 'push_notifications_desc'), style: TextStyle(fontSize: 12, color: c.textMuted)),
                          ),
                          Divider(height: 1, color: c.border),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: caseUpdateEmails,
                            activeThumbColor: c.primary,
                            onChanged: (v) => setState(() => caseUpdateEmails = v),
                            title: Text(AppText.of(context, 'case_update_emails'), style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                            subtitle: Text(AppText.of(context, 'case_update_emails_desc'), style: TextStyle(fontSize: 12, color: c.textMuted)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  _sectionTitle(context, AppText.of(context, 'permissions')),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                    child: Column(
                      children: [
                        _permissionRow(context, Icons.camera_alt_outlined, AppText.of(context, 'camera'), AppText.of(context, 'allowed')),
                        Divider(height: 1, color: c.border),
                        _permissionRow(context, Icons.mic_none_outlined, AppText.of(context, 'microphone'), AppText.of(context, 'allowed')),
                        Divider(height: 1, color: c.border),
                        _permissionRow(context, Icons.location_on_outlined, AppText.of(context, 'location_permission'), AppText.of(context, 'while_using_app')),
                      ],
                    ),
                  ),

                  _sectionTitle(context, AppText.of(context, 'more')),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                    child: Column(
                      children: [
                        _linkRow(context, Icons.shield_outlined, AppText.of(context, 'privacy_policy'), privacyPolicyContent),
                        Divider(height: 1, color: c.border),
                        _linkRow(context, Icons.help_outline, AppText.of(context, 'help_faqs'), helpFaqsContent),
                        Divider(height: 1, color: c.border),
                        _linkRow(context, Icons.info_outline, AppText.of(context, 'about_us'), aboutUsContent),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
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
                  Center(child: Text('Version 1.0.0 · Prototype', style: TextStyle(fontSize: 11, color: c.textMuted))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
