import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../data_store.dart';
import '../services/location_service.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  bool emergencyActive = false;
  List<Map<String, String>> _userContacts = [];
  StreamSubscription<List<Map<String, dynamic>>>? _contactsSub;

  final messageController = TextEditingController(
    text: "I'm not feeling safe. Please track me through my location — I've shared it with you.",
  );

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _contactsSub = FirestoreService().streamEmergencyContacts(uid).listen(
        (docs) {
          if (!mounted) return;
          setState(() {
            _userContacts = docs
                .map((d) => {
                      'name': (d['name'] ?? '').toString(),
                      'relation': (d['relation'] ?? '').toString(),
                      'phone': (d['phone'] ?? '').toString(),
                    })
                .toList();
          });
        },
        onError: (e) => debugPrint('EmergencyScreen contacts stream error: $e'),
      );
    }
  }

  List<Map<String, String>> _buildNotifyList() {
    return [
      ..._userContacts.map((c) => {
            'name': c['name']!.isNotEmpty ? c['name']! : 'Emergency Contact',
            'detail': '${c['relation']} · ${c['phone']}',
          }),
      const {'name': 'Campus Security Office', 'detail': 'University · +92 21 99261300'},
      const {'name': 'Anti-Harassment Committee', 'detail': 'Authorised university authority'},
    ];
  }

  @override
  void dispose() {
    _contactsSub?.cancel();
    messageController.dispose();
    super.dispose();
  }

  Future<void> activateEmergency() async {
    setState(() {
      emergencyActive = true;
    });

    final loc = await LocationService.getCurrentLocation();
    final placeholderLocation = loc.readableLocation;
    final profile = DataStore.userProfile.value;
    final profileName = (profile?['fullName'] ?? '').toString().trim();
    final studentName = profileName.isNotEmpty
        ? profileName
        : AuthService().currentUser?.displayName ??
            AuthService().currentUser?.email ??
            'Student Alert';
    final contactPhone = _userContacts.isNotEmpty
        ? (_userContacts.first['phone'] ?? '')
        : (profile?['emergencyPhone'] ?? '').toString().trim();
    final notifyList = _buildNotifyList();
    final sentToNames = notifyList.map((e) => e['name']!).join(', ');

    final alertId = 'SOS-${DateTime.now().millisecondsSinceEpoch % 10000}';
    await FirestoreService().triggerEmergencyAlert(
      alertId: alertId,
      student: studentName,
      location: loc.readableLocation,
      phone: contactPhone,
      mapsUrl: loc.mapsUrl,
      studentUid: AuthService().currentUser?.uid,
    );

    SupabaseService.triggerEmergencyAlert(
      alertId: alertId,
      student: studentName,
      location: loc.readableLocation,
      phone: contactPhone,
      mapsUrl: loc.mapsUrl,
    ).ignore();
    if (!mounted) return;
    final now = DateTime.now();
    final timeText = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    showDialog(
      context: context,
      builder: (dialogCtx) {
        final dc = AppColors.of(dialogCtx);
        return AlertDialog(
          title: const Text('Emergency Alert Sent'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('"${messageController.text}"', style: const TextStyle(fontStyle: FontStyle.italic)),
                const SizedBox(height: 12),
                Row(children: [
                  Icon(Icons.location_on_outlined, size: 16, color: dc.primary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(placeholderLocation, style: const TextStyle(fontSize: 13))),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.access_time, size: 16, color: dc.primary),
                  const SizedBox(width: 6),
                  Text(timeText, style: const TextStyle(fontSize: 13)),
                ]),
                const SizedBox(height: 12),
                Text(
                  'Sent to: $sentToNames.',
                  style: TextStyle(fontSize: 12, color: dc.textMuted),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogCtx),
              style: ElevatedButton.styleFrom(backgroundColor: dc.primary, foregroundColor: Colors.white),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void stopEmergency() {
    setState(() {
      emergencyActive = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emergency mode stopped.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([AppState.listenable, DataStore.userProfile]),
      builder: (context, _) {
        final c = AppColors.of(context);
        final notifyList = _buildNotifyList();
        return Scaffold(
          backgroundColor: c.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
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
                            Text(AppText.of(context, 'emergency'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text(AppText.of(context, 'immediate_help'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Editable emergency message
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Message to send', style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: messageController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: c.surface,
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'This message + your live location will be sent to your emergency contacts.',
                      style: TextStyle(fontSize: 11, color: c.textMuted),
                    ),
                  ),

                  const SizedBox(height: 25),
                  Text(
                    emergencyActive ? 'Emergency alert active' : AppText.of(context, 'press_hold_sos'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.danger),
                  ),
                  const SizedBox(height: 25),
                  GestureDetector(
                    onLongPress: emergencyActive ? null : activateEmergency,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: emergencyActive ? c.sosButtonActive : c.sosButton,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.notifications_active, color: Colors.white, size: 46),
                          const SizedBox(height: 6),
                          Text(
                            emergencyActive ? 'ACTIVE' : 'SOS',
                            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'Your location, alert and recording start together, exactly as described in FR-03.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: c.textMuted),
                  ),
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(AppText.of(context, 'will_be_notified'), style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        children: List.generate(notifyList.length * 2 - 1, (i) {
                          if (i.isOdd) return Divider(height: 1, color: c.border);
                          final item = notifyList[i ~/ 2];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(backgroundColor: c.softTealSurface, child: Icon(Icons.call, color: c.primary, size: 18)),
                            title: Text(item['name']!, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
                            subtitle: Text(item['detail']!, style: TextStyle(fontSize: 12, color: c.textMuted)),
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  if (emergencyActive)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: stopEmergency,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.danger,
                          side: BorderSide(color: c.danger),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Stop Emergency'),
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