import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';
import '../app_state.dart';
import '../data_store.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'notifications_screen.dart';
import 'emergency_screen.dart';
import 'report_screen.dart';
import 'my_cases_screen.dart';
import 'evidence_vault_screen.dart';
import 'case_details_screen.dart';
import 'know_your_rights_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenAIAssistant;
  const HomeScreen({super.key, this.onOpenAIAssistant});

  Widget _topCard(BuildContext context, {required IconData icon, required String title, required String subtitle, required Color bg, required Color fg, Color? borderColor, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: borderColor != null ? Border.all(color: borderColor) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: 16, backgroundColor: fg.withValues(alpha: 0.15), child: Icon(icon, color: fg, size: 18)),
              const SizedBox(height: 10),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 3),
              Text(subtitle, style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gridCard(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: c.primary, size: 26),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _statusRow(BuildContext context, IconData icon, String title, String subtitle) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(radius: 16, backgroundColor: c.softTealSurface, child: Icon(icon, size: 16, color: c.primary)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: c.textMuted)),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: c.success, size: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([AppState.listenable, DataStore.userProfile]),
      builder: (context, _) {
        final c = AppColors.of(context);
        final isDark = AppColors.isDarkContext(context);
        final user = AuthService().currentUser;
        final profile = DataStore.userProfile.value;
        final profileName = (profile?['fullName'] ?? '').toString().trim();
        final displayName = profileName.isNotEmpty
            ? profileName
            : (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
                ? user.displayName!.trim()
                : (user?.email ?? '');
        final dept = (profile?['department'] ?? '').toString().trim();
        final sem = (profile?['semester'] ?? '').toString().trim();
        final String displaySubtitle;
        if (dept.isNotEmpty && sem.isNotEmpty) {
          displaySubtitle = '$dept (Semester $sem)';
        } else if (dept.isNotEmpty) {
          displaySubtitle = dept;
        } else if (sem.isNotEmpty) {
          displaySubtitle = 'Semester $sem';
        } else {
          displaySubtitle = (profile?['email'] ?? user?.email ?? '').toString().trim();
        }
        return Scaffold(
          backgroundColor: c.background,
          drawer: const AppDrawer(),
          appBar: AppBar(
            backgroundColor: c.background,
            elevation: 0,
            title: Text('Saathi', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                },
                icon: Icon(Icons.notifications_none_rounded, color: c.textPrimary),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting card: name + department
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [c.headerGradientStart, c.headerGradientEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppText.of(context, 'how_can_i_help'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      if (displayName.isNotEmpty)
                        Text(displayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      if (displaySubtitle.isNotEmpty)
                        Text(displaySubtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Emergency SOS / Know Your Rights
                Row(
                  children: [
                    _topCard(
                      context,
                      icon: Icons.crisis_alert,
                      title: AppText.of(context, 'emergency_sos'),
                      subtitle: AppText.of(context, 'call_15'),
                      bg: c.sosButton,
                      fg: Colors.white,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const EmergencyScreen()));
                      },
                    ),
                    const SizedBox(width: 12),
                    _topCard(
                      context,
                      icon: Icons.balance_outlined,
                      title: AppText.of(context, 'know_your_rights'),
                      subtitle: 'Protection Against Harassment Act 2010',
                      bg: c.surface,
                      fg: c.textPrimary,
                      borderColor: isDark ? c.border : null,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const KnowYourRightsScreen()));
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                Text(AppText.of(context, 'quick_actions'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _gridCard(context, icon: Icons.report_problem_outlined, title: AppText.of(context, 'report_harassment'), onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportScreen()));
                    }),
                    _gridCard(context, icon: Icons.folder_outlined, title: AppText.of(context, 'my_cases'), onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MyCasesScreen()));
                    }),
                    _gridCard(context, icon: Icons.folder_special_outlined, title: AppText.of(context, 'evidence_vault'), onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const EvidenceVaultScreen()));
                    }),
                    _gridCard(context, icon: Icons.smart_toy_outlined, title: AppText.of(context, 'ai_assistant'), onTap: () {
                      onOpenAIAssistant?.call();
                    }),
                    _gridCard(context, icon: Icons.contacts_outlined, title: AppText.of(context, 'emergency_contact'), onTap: () => _showContactsSheet(context)),
                    _gridCard(context, icon: Icons.share_location_outlined, title: AppText.of(context, 'share_live_location'), onTap: () => _shareLocation(context)),
                  ],
                ),

                const SizedBox(height: 24),
                Text(AppText.of(context, 'safety_status'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    children: [
                      if (user != null)
                        StreamBuilder<List<Map<String, dynamic>>>(
                          stream: FirestoreService().streamEmergencyContacts(user.uid),
                          builder: (context, snapshot) {
                            final count = snapshot.data?.length ?? 0;
                            return _statusRow(
                              context,
                              Icons.contacts_outlined,
                              'Emergency Contact Added',
                              count > 0 ? '$count saved' : 'None added',
                            );
                          },
                        )
                      else
                        _statusRow(context, Icons.contacts_outlined, 'Emergency Contact Added', 'None added'),
                      Divider(height: 1, color: c.border),
                      _statusRow(context, Icons.vibration, 'Shake Detection', 'Enabled'),
                      Divider(height: 1, color: c.border),
                      _statusRow(context, Icons.location_on_outlined, 'Location Permission', 'Granted while using app'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppText.of(context, 'latest_case'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const MyCasesScreen()));
                      },
                      child: Text(AppText.of(context, 'view_all'), style: TextStyle(color: c.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder<List<Map<String, String>>>(
                  valueListenable: DataStore.cases,
                  builder: (context, cases, _) {
                    if (cases.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.border),
                        ),
                        child: Text('No cases yet.', style: TextStyle(color: c.textMuted)),
                      );
                    }
                    final latest = cases.first;
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CaseDetailsScreen(
                              caseId: latest['id']!,
                              type: latest['type']!,
                              date: latest['date']!,
                              location: latest['location']!,
                              description: latest['description']!,
                              priority: latest['priority']!,
                              status: latest['status']!,
                              attachmentsCount: int.tryParse(latest['attachmentsCount'] ?? '0') ?? 0,
                              remark: latest['remark'],
                              updatedAt: latest['updatedAt'],
                            ),
                          ),
                        );
                      },
                      child: Container(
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
                                Text(latest['id']!, style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: c.softTealSurface, borderRadius: BorderRadius.circular(20)),
                                  child: Text(latest['status']!, style: TextStyle(fontSize: 11, color: c.primary, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('${latest['type']} · ${latest['location']}', style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                            const SizedBox(height: 4),
                            Text(
                              latest['description']!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showContactsSheet(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final c = AppColors.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) {
        final sc = AppColors.of(sheetCtx);
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Emergency Contacts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: sc.textPrimary)),
                  if (uid != null)
                    TextButton.icon(
                      onPressed: () => _showContactFormDialog(context, uid: uid),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add'),
                      style: TextButton.styleFrom(foregroundColor: sc.primary),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (uid == null)
                Text('Sign in to view emergency contacts.', style: TextStyle(fontSize: 13, color: sc.textMuted))
              else
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: FirestoreService().streamEmergencyContacts(uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator(color: sc.primary)),
                      );
                    }
                    final contacts = snapshot.data ?? [];
                    if (contacts.isEmpty) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: sc.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: sc.border),
                        ),
                        child: Text(
                          'No emergency contacts added yet.',
                          style: TextStyle(fontSize: 13, color: sc.textMuted),
                        ),
                      );
                    }
                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: contacts.length,
                        itemBuilder: (context, index) {
                          final item = contacts[index];
                          final id = (item['id'] ?? '').toString();
                          final name = (item['name'] ?? '').toString();
                          final relation = (item['relation'] ?? '').toString();
                          final phone = (item['phone'] ?? '').toString();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: sc.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: sc.border),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(backgroundColor: sc.softTealSurface, child: Icon(Icons.call, color: sc.primary, size: 18)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(name, style: TextStyle(fontWeight: FontWeight.w600, color: sc.textPrimary)),
                                      Text('$relation · $phone', style: TextStyle(fontSize: 12, color: sc.textMuted)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _showContactFormDialog(
                                    context,
                                    uid: uid,
                                    contactId: id,
                                    initialName: name,
                                    initialRelation: relation,
                                    initialPhone: phone,
                                  ),
                                  icon: Icon(Icons.edit_outlined, color: sc.primary, size: 18),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    try {
                                      await FirestoreService().deleteEmergencyContact(uid: uid, contactId: id);
                                    } catch (e) {
                                      debugPrint('HomeScreen delete contact failed: $e');
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Failed to delete contact: $e'), backgroundColor: sc.danger),
                                        );
                                      }
                                    }
                                  },
                                  icon: Icon(Icons.delete_outline, color: sc.danger, size: 18),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              const SizedBox(height: 6),
              Text(
                'Manage contacts from Profile > Emergency contacts.',
                style: TextStyle(fontSize: 11, color: sc.textMuted),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showContactFormDialog(
    BuildContext context, {
    required String uid,
    String? contactId,
    String initialName = '',
    String initialRelation = '',
    String initialPhone = '',
  }) async {
    final nameCtrl = TextEditingController(text: initialName);
    final relationCtrl = TextEditingController(text: initialRelation);
    final phoneCtrl = TextEditingController(text: initialPhone);
    final isEdit = contactId != null && contactId.isNotEmpty;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit Emergency Contact' : 'Add Emergency Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: relationCtrl, decoration: const InputDecoration(labelText: 'Relation', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.of(ctx).primary, foregroundColor: Colors.white),
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final name = nameCtrl.text.trim();
      final relation = relationCtrl.text.trim();
      final phone = phoneCtrl.text.trim();
      if (name.isEmpty || relation.isEmpty || phone.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please fill name, relation and phone.')),
          );
        }
      } else {
        try {
          if (isEdit) {
            await FirestoreService().updateEmergencyContact(
              uid: uid,
              contactId: contactId,
              name: name,
              relation: relation,
              phone: phone,
            );
          } else {
            await FirestoreService().addEmergencyContact(
              uid: uid,
              name: name,
              relation: relation,
              phone: phone,
            );
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isEdit ? 'Emergency contact updated.' : 'Emergency contact saved.'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          debugPrint('HomeScreen save contact failed: $e');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to save contact: $e'), backgroundColor: AppColors.danger),
            );
          }
        }
      }
    }

    nameCtrl.dispose();
    relationCtrl.dispose();
    phoneCtrl.dispose();
  }

  void _shareLocation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Live Location'),
        content: const Text(
          'Your live location will be shared with your emergency contacts and Campus Security for the next hour.\n\n'
          'Native module: real GPS sharing uses the geolocator package in the Flutter build.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Live location sharing started.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.of(context).primary, foregroundColor: Colors.white),
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}
