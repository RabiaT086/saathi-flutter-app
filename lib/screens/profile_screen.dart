import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../data_store.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'login_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  const ProfileScreen({super.key, this.onBackToHome});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, String>> contacts = [];
  bool _isSavingContact = false;
  StreamSubscription<List<Map<String, dynamic>>>? _contactsSub;
  StreamSubscription<User?>? _authSub;

  bool shakeDetection = true;
  bool autoRecord = true;
  bool pushNotifications = true;
  bool caseUpdateEmails = false;
  bool shareLocationWithAuthority = true;
  bool hideIdentityFromPeers = true;

  bool isEditing = false;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final departmentController = TextEditingController();
  final semesterController = TextEditingController();
  String? selectedShift;
  String? selectedSemester;
  static const List<String> _shifts = ['Morning', 'Evening'];
  static const List<String> _semesters = ['1', '2', '3', '4', '5', '6', '7', '8'];

  final newContactNameController = TextEditingController();
  final newContactRelationController = TextEditingController();
  final newContactPhoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    DataStore.userProfile.addListener(_syncFromDataStore);
    String? activeUid;
    _authSub = AuthService().authStateChanges.listen((user) {
      if (!mounted) return;
      if (user == null) {
        activeUid = null;
        _contactsSub?.cancel();
        _contactsSub = null;
        setState(() {
          contacts = [];
          nameController.clear();
          emailController.clear();
          departmentController.clear();
          semesterController.clear();
          selectedShift = null;
          selectedSemester = null;
        });
      } else if (user.uid != activeUid) {
        activeUid = user.uid;
        if (nameController.text.isEmpty && (user.displayName ?? '').isNotEmpty) {
          nameController.text = user.displayName!;
        }
        if (emailController.text.isEmpty && (user.email ?? '').isNotEmpty) {
          emailController.text = user.email!;
        }
        _syncFromDataStore();
        _subscribeContacts(user.uid);
        _loadProfileFromFirestore(user.uid);
      }
    });
  }

  void _subscribeContacts(String uid) {
    _contactsSub?.cancel();
    _contactsSub = FirestoreService().streamEmergencyContacts(uid).listen(
      (docs) {
        if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
        setState(() {
          contacts = docs
              .map((d) => {
                    'id': (d['id'] ?? '').toString(),
                    'name': (d['name'] ?? '').toString(),
                    'relation': (d['relation'] ?? '').toString(),
                    'phone': (d['phone'] ?? '').toString(),
                  })
              .toList();
        });
      },
      onError: (e) {
        debugPrint('ProfileScreen: emergency contacts stream error: $e');
      },
    );
  }

  Future<void> _addContact() async {
    final name = newContactNameController.text.trim();
    final relation = newContactRelationController.text.trim();
    final phone = newContactPhoneController.text.trim();

    if (name.isEmpty || relation.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill name, relation and phone.')),
      );
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be signed in to add an emergency contact.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _isSavingContact = true);
    try {
      await FirestoreService().addEmergencyContact(
        uid: uid,
        name: name,
        relation: relation,
        phone: phone,
      );
      if (!mounted) return;
      newContactNameController.clear();
      newContactRelationController.clear();
      newContactPhoneController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Emergency contact saved.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint('ProfileScreen._addContact failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save contact: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingContact = false);
    }
  }

  Future<void> _editContactDialog(Map<String, String> contact) async {
    final editName = TextEditingController(text: contact['name'] ?? '');
    final editRelation = TextEditingController(text: contact['relation'] ?? '');
    final editPhone = TextEditingController(text: contact['phone'] ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Emergency Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: editName,
              decoration: InputDecoration(labelText: AppText.of(context, 'name'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: editRelation,
              decoration: InputDecoration(labelText: AppText.of(context, 'relation'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: editPhone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: AppText.of(context, 'phone'), border: const OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.of(ctx).primary, foregroundColor: Colors.white),
            child: Text(AppText.of(context, 'save')),
          ),
        ],
      ),
    );

    if (saved == true) {
      final name = editName.text.trim();
      final relation = editRelation.text.trim();
      final phone = editPhone.text.trim();
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final contactId = contact['id'] ?? '';

      if (name.isEmpty || relation.isEmpty || phone.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please fill name, relation and phone.')),
          );
        }
      } else if (uid != null && contactId.isNotEmpty) {
        try {
          await FirestoreService().updateEmergencyContact(
            uid: uid,
            contactId: contactId,
            name: name,
            relation: relation,
            phone: phone,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Emergency contact updated.'), backgroundColor: Colors.green),
            );
          }
        } catch (e) {
          debugPrint('ProfileScreen._editContactDialog failed: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to update contact: $e'), backgroundColor: AppColors.danger),
            );
          }
        }
      }
    }

    editName.dispose();
    editRelation.dispose();
    editPhone.dispose();
  }

  Future<void> _deleteContact(Map<String, String> contact) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final contactId = contact['id'] ?? '';
    if (uid == null || contactId.isEmpty) return;

    try {
      await FirestoreService().deleteEmergencyContact(uid: uid, contactId: contactId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Emergency contact deleted.')),
        );
      }
    } catch (e) {
      debugPrint('ProfileScreen._deleteContact failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete contact: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  void _syncFromDataStore() {
    if (isEditing || !mounted) return;
    final profile = DataStore.userProfile.value;
    if (profile == null) return;
    _applyProfile(profile);
  }

  void _applyProfile(Map<String, dynamic> profile) {
    setState(() {
      final fullName = (profile['fullName'] ?? '').toString().trim();
      final email = (profile['email'] ?? '').toString().trim();
      final dept = (profile['department'] ?? '').toString().trim();
      final shift = (profile['shift'] ?? '').toString().trim();
      final sem = (profile['semester'] ?? '').toString().trim();
      if (fullName.isNotEmpty) nameController.text = fullName;
      if (email.isNotEmpty) emailController.text = email;
      departmentController.text = dept;
      semesterController.text = sem;
      selectedShift = _shifts.contains(shift) ? shift : null;
      selectedSemester = _semesters.contains(sem) ? sem : null;

      final settings = profile['safetySettings'];
      if (settings is Map) {
        if (settings['shakeDetection'] is bool) shakeDetection = settings['shakeDetection'] as bool;
        if (settings['autoRecord'] is bool) autoRecord = settings['autoRecord'] as bool;
        if (settings['pushNotifications'] is bool) pushNotifications = settings['pushNotifications'] as bool;
        if (settings['caseUpdateEmails'] is bool) caseUpdateEmails = settings['caseUpdateEmails'] as bool;
        if (settings['shareLocationWithAuthority'] is bool) {
          shareLocationWithAuthority = settings['shareLocationWithAuthority'] as bool;
        }
        if (settings['hideIdentityFromPeers'] is bool) {
          hideIdentityFromPeers = settings['hideIdentityFromPeers'] as bool;
        }
      }
    });
  }

  Future<void> _loadProfileFromFirestore(String uid) async {
    final profile = await FirestoreService().getUserProfile(uid);
    if (profile != null && mounted) {
      _applyProfile(profile);
    }
  }

  Future<void> _saveSafetySettings() async {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) return;
    try {
      await FirestoreService().updateUserProfile(
        uid: uid,
        safetySettings: {
          'shakeDetection': shakeDetection,
          'autoRecord': autoRecord,
          'pushNotifications': pushNotifications,
          'caseUpdateEmails': caseUpdateEmails,
          'shareLocationWithAuthority': shareLocationWithAuthority,
          'hideIdentityFromPeers': hideIdentityFromPeers,
        },
      );
    } catch (e) {
      debugPrint('ProfileScreen._saveSafetySettings error: $e');
    }
  }

  @override
  void dispose() {
    _contactsSub?.cancel();
    _authSub?.cancel();
    DataStore.userProfile.removeListener(_syncFromDataStore);
    nameController.dispose();
    emailController.dispose();
    departmentController.dispose();
    semesterController.dispose();
    newContactNameController.dispose();
    newContactRelationController.dispose();
    newContactPhoneController.dispose();
    super.dispose();
  }

  Widget _toggleRow(BuildContext context, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: c.textMuted)),
              ],
            ),
          ),
          Switch(value: value, activeThumbColor: c.primary, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _infoField(BuildContext context, String label, TextEditingController controller) {
    final c = AppColors.of(context);
    if (!isEditing) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(controller.text, style: TextStyle(fontSize: 12, color: c.textSecondary)),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
      ),
    );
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
                          onPressed: () {
                            if (widget.onBackToHome != null) {
                              widget.onBackToHome!();
                            } else if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const SizedBox(width: 4),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppText.of(context, 'profile'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text(AppText.of(context, 'manage_account_safety'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Name / Dept / Email / Edit / Change password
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
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: c.softTealSurface,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.primary, width: 2),
                              ),
                              child: Icon(Icons.person_rounded, size: 32, color: c.primary),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: isEditing
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _infoField(context, AppText.of(context, 'name'), nameController),
                                        _infoField(context, AppText.of(context, 'department'), departmentController),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: DropdownButtonFormField<String>(
                                            initialValue: selectedShift,
                                            dropdownColor: c.surface,
                                            decoration: InputDecoration(
                                              labelText: AppText.of(context, 'shift'),
                                              border: const OutlineInputBorder(),
                                              isDense: true,
                                            ),
                                            items: _shifts
                                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                                .toList(),
                                            onChanged: (v) => setState(() => selectedShift = v),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: DropdownButtonFormField<String>(
                                            initialValue: selectedSemester,
                                            dropdownColor: c.surface,
                                            decoration: InputDecoration(
                                              labelText: AppText.of(context, 'semester'),
                                              border: const OutlineInputBorder(),
                                              isDense: true,
                                            ),
                                            items: _semesters
                                                .map((s) => DropdownMenuItem(value: s, child: Text('Semester $s')))
                                                .toList(),
                                            onChanged: (v) {
                                              setState(() {
                                                selectedSemester = v;
                                                semesterController.text = v ?? '';
                                              });
                                            },
                                          ),
                                        ),
                                        _infoField(context, AppText.of(context, 'email'), emailController),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(nameController.text.isNotEmpty ? nameController.text : 'No name set', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                                        if (departmentController.text.isNotEmpty || semesterController.text.isNotEmpty || (selectedShift != null && selectedShift!.isNotEmpty))
                                          Text(
                                            [
                                              if (departmentController.text.isNotEmpty) departmentController.text,
                                              if (selectedShift != null && selectedShift!.isNotEmpty) selectedShift!,
                                              if (semesterController.text.isNotEmpty) 'Semester ${semesterController.text}',
                                            ].join(' · '),
                                            style: TextStyle(fontSize: 12, color: c.textSecondary),
                                          ),
                                        Text(emailController.text, style: TextStyle(fontSize: 12, color: c.textMuted)),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(color: c.border),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: () async {
                                if (isEditing) {
                                  final user = AuthService().currentUser;
                                  if (user != null) {
                                    try {
                                      await FirestoreService().updateUserProfile(
                                        uid: user.uid,
                                        fullName: nameController.text.trim(),
                                        email: emailController.text.trim(),
                                        department: departmentController.text.trim(),
                                        shift: selectedShift,
                                        semester: selectedSemester ?? semesterController.text.trim(),
                                      );
                                      if (nameController.text.trim().isNotEmpty) {
                                        await user.updateDisplayName(nameController.text.trim());
                                      }
                                    } catch (e) {
                                      debugPrint('Profile save error: $e');
                                    }
                                  }
                                }
                                if (mounted) {
                                  setState(() => isEditing = !isEditing);
                                }
                              },
                              icon: Icon(isEditing ? Icons.check : Icons.edit_outlined, size: 18),
                              label: Text(isEditing ? AppText.of(context, 'save') : AppText.of(context, 'edit_profile')),
                              style: TextButton.styleFrom(foregroundColor: c.primary, padding: EdgeInsets.zero),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen()));
                              },
                              child: Text(AppText.of(context, 'change_password'), style: TextStyle(color: c.primary, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Emergency contacts
                  const SizedBox(height: 25),
                  Text(AppText.of(context, 'emergency_contacts'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  const SizedBox(height: 10),
                  if (contacts.isEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(
                        'No emergency contacts added yet.',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ),
                  ...contacts.map((contact) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(contact['name']!, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                                  Text('${contact['relation']} · ${contact['phone']}', style: TextStyle(fontSize: 12, color: c.textMuted)),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _editContactDialog(contact),
                              icon: Icon(Icons.edit_outlined, color: c.primary, size: 20),
                              tooltip: 'Edit',
                            ),
                            IconButton(
                              onPressed: () => _deleteContact(contact),
                              icon: Icon(Icons.delete_outline, color: c.danger, size: 20),
                              tooltip: 'Delete',
                            ),
                          ],
                        ),
                      )),

                  // Add contact
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppText.of(context, 'add_contact'), style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: newContactNameController,
                          decoration: InputDecoration(labelText: AppText.of(context, 'name'), border: const OutlineInputBorder()),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: newContactRelationController,
                                decoration: InputDecoration(labelText: AppText.of(context, 'relation'), border: const OutlineInputBorder()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: newContactPhoneController,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(labelText: AppText.of(context, 'phone'), border: const OutlineInputBorder()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isSavingContact ? null : _addContact,
                            icon: const Icon(Icons.add),
                            label: Text(_isSavingContact ? 'Saving...' : '+ ${AppText.of(context, 'add_contact')}'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Safety settings -- inline toggles
                  const SizedBox(height: 25),
                  Text(AppText.of(context, 'safety_settings'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      children: [
                        _toggleRow(context, AppText.of(context, 'shake_detection'), AppText.of(context, 'shake_detection_desc'), shakeDetection, (v) {
                          setState(() => shakeDetection = v);
                          _saveSafetySettings();
                        }),
                        Divider(height: 1, color: c.border),
                        _toggleRow(context, AppText.of(context, 'auto_record'), AppText.of(context, 'auto_record_desc'), autoRecord, (v) {
                          setState(() => autoRecord = v);
                          _saveSafetySettings();
                        }),
                        Divider(height: 1, color: c.border),
                        _toggleRow(context, AppText.of(context, 'push_notifications'), AppText.of(context, 'push_notifications_desc'), pushNotifications, (v) {
                          setState(() => pushNotifications = v);
                          _saveSafetySettings();
                        }),
                        Divider(height: 1, color: c.border),
                        _toggleRow(context, AppText.of(context, 'case_update_emails'), AppText.of(context, 'case_update_emails_desc'), caseUpdateEmails, (v) {
                          setState(() => caseUpdateEmails = v);
                          _saveSafetySettings();
                        }),
                        Divider(height: 1, color: c.border),
                        _toggleRow(context, AppText.of(context, 'share_location_authority'), AppText.of(context, 'share_location_authority_desc'), shareLocationWithAuthority, (v) {
                          setState(() => shareLocationWithAuthority = v);
                          _saveSafetySettings();
                        }),
                        Divider(height: 1, color: c.border),
                        _toggleRow(context, AppText.of(context, 'hide_identity_peers'), AppText.of(context, 'hide_identity_peers_desc'), hideIdentityFromPeers, (v) {
                          setState(() => hideIdentityFromPeers = v);
                          _saveSafetySettings();
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Native module: Toggles map to Flutter permission handlers (permission_handler, sensors_plus) and are persisted per-user in Firestore.',
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),

                  // Logout
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await AppState.markOnboardingSeen();
                        await AuthService().signOut();
                        if (!context.mounted) return;
                        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(AppText.of(context, 'logout')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.sosButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
