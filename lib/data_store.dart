import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'services/auth_service.dart';
import 'services/firestore_service.dart';

/// Live data store for Saathi.
/// Data comes from Firestore for the CURRENT signed-in user only:
/// - students see only their own profile, complaints, evidence and notifications
/// - admins (users/{uid}.role == 'admin') see all complaints and SOS alerts
/// Everything is cleared on logout and reloaded fresh on every login.
class DataStore {
  static final ValueNotifier<Map<String, dynamic>?> userProfile = ValueNotifier(null);
  static final ValueNotifier<List<Map<String, String>>> cases = ValueNotifier([]);
  static final ValueNotifier<List<Map<String, String>>> emergencyAlerts = ValueNotifier([]);
  static final ValueNotifier<List<Map<String, String>>> evidenceFiles = ValueNotifier([]);
  static final ValueNotifier<List<Map<String, String>>> notifications = ValueNotifier([]);

  static StreamSubscription<User?>? _authSub;
  static StreamSubscription<Map<String, dynamic>?>? _profileSub;
  static StreamSubscription<List<Map<String, dynamic>>>? _casesSub;
  static StreamSubscription<List<Map<String, dynamic>>>? _alertsSub;
  static StreamSubscription<List<Map<String, dynamic>>>? _evidenceSub;
  static StreamSubscription<List<Map<String, dynamic>>>? _notificationsSub;
  static bool _isAdminActive = false;
  static String? _activeUid;

  /// Call once at app start (after Firebase.initializeApp).
  static void init() {
    _authSub?.cancel();
    _authSub = AuthService().authStateChanges.listen(_onAuthChanged);
  }

  /// Synchronously clears all in-memory user state and cancels active streams.
  /// Call on logout so previous account data can never leak into the next session.
  static Future<void> clear() async {
    await _profileSub?.cancel();
    await _casesSub?.cancel();
    await _alertsSub?.cancel();
    await _evidenceSub?.cancel();
    await _notificationsSub?.cancel();
    _profileSub = null;
    _casesSub = null;
    _alertsSub = null;
    _evidenceSub = null;
    _notificationsSub = null;
    _isAdminActive = false;
    _activeUid = null;

    userProfile.value = null;
    cases.value = [];
    emergencyAlerts.value = [];
    evidenceFiles.value = [];
    notifications.value = [];
  }

  /// Reload streams for the currently authenticated user (e.g., after admin role assignment).
  static Future<void> reloadForCurrentUser() async {
    await _onAuthChanged(FirebaseAuth.instance.currentUser);
  }

  static Future<void> _attachRoleStreams(String uid, bool isAdmin) async {
    if (FirebaseAuth.instance.currentUser?.uid != uid) return;
    _isAdminActive = isAdmin;

    await _casesSub?.cancel();
    await _alertsSub?.cancel();
    _casesSub = null;
    _alertsSub = null;

    final fs = FirestoreService();

    _casesSub = fs
        .streamComplaints(studentUid: isAdmin ? null : uid)
        .listen(
      (docs) => cases.value = docs.map(_complaintToMap).toList(),
      onError: (e) => debugPrint('DataStore: complaints stream error (isAdmin=$isAdmin): $e'),
    );

    if (isAdmin) {
      _alertsSub = fs.streamEmergencyAlerts().listen(
        (docs) => emergencyAlerts.value = docs.map(_alertToMap).toList(),
        onError: (e) => debugPrint('DataStore: alerts stream error: $e'),
      );
    } else {
      emergencyAlerts.value = [];
    }
  }

  static Future<void> _onAuthChanged(User? user) async {
    await clear();

    if (user == null) return;

    _activeUid = user.uid;
    final fs = FirestoreService();

    _profileSub = fs.streamUserProfile(user.uid).listen(
      (data) {
        if (_activeUid != user.uid) return;
        userProfile.value = data;
        final nowAdmin = data?['role'] == 'admin';
        if (nowAdmin != _isAdminActive) {
          _attachRoleStreams(user.uid, nowAdmin);
        }
      },
      onError: (e) => debugPrint('DataStore: profile stream error: $e'),
    );

    var isAdmin = false;
    try {
      final profile = await fs.getUserProfile(user.uid);
      if (profile != null) {
        userProfile.value = profile;
      }
      isAdmin = profile?['role'] == 'admin';
    } catch (e) {
      debugPrint('DataStore: role check failed: $e');
    }

    // User may have changed while we were waiting.
    if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;

    await _attachRoleStreams(user.uid, isAdmin);

    _evidenceSub = fs.streamEvidenceFiles(user.uid).listen(
      (docs) => evidenceFiles.value = docs.map(_evidenceToMap).toList(),
      onError: (e) => debugPrint('DataStore: evidence stream error: $e'),
    );

    _notificationsSub = fs.streamNotifications(user.uid).listen(
      (docs) => notifications.value = docs.map(_notificationToMap).toList(),
      onError: (e) => debugPrint('DataStore: notifications stream error: $e'),
    );
  }

  static Map<String, String> _complaintToMap(Map<String, dynamic> d) {
    String s(String key) => (d[key] ?? '').toString();
    final attachments = d['attachments'];
    final attachmentsCount = attachments is List ? attachments.length : 0;
    final map = <String, String>{
      'id': s('caseId'),
      'student': s('student'),
      'type': s('type'),
      'date': s('incidentDate'),
      'description': s('description'),
      'priority': s('priority'),
      'status': s('status'),
      'location': s('location'),
      'attachmentsCount': '$attachmentsCount',
    };
    final remark = s('remark');
    if (remark.isNotEmpty) map['remark'] = remark;
    final updatedAt = d['updatedAt'];
    if (updatedAt is Timestamp) {
      final dt = updatedAt.toDate();
      map['updatedAt'] =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return map;
  }

  static Map<String, String> _evidenceToMap(Map<String, dynamic> d) {
    String s(String key) => (d[key] ?? '').toString();
    return {
      'id': s('id'),
      'name': s('name'),
      'size': s('size'),
      'date': s('date'),
      'caseId': s('caseId'),
      'type': s('type'),
      'url': s('url'),
    };
  }

  static Map<String, String> _notificationToMap(Map<String, dynamic> d) {
    String s(String key) => (d[key] ?? '').toString();
    return {
      'id': s('id'),
      'title': s('title'),
      'message': s('message'),
      'caseId': s('caseId'),
      'time': _timeAgo(d['createdAt']),
    };
  }

  static Map<String, String> _alertToMap(Map<String, dynamic> d) {
    String s(String key) => (d[key] ?? '').toString();
    return {
      'id': s('alertId'),
      'student': s('student'),
      'location': s('location'),
      'time': _timeAgo(d['timestamp']),
      'status': s('status'),
      'phone': s('phone'),
    };
  }

  static String _timeAgo(dynamic ts) {
    if (ts is! Timestamp) return 'just now';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hrs ago';
    return '${diff.inDays} days ago';
  }

  /// Generates a unique case id for a new complaint.
  static String generateCaseId() {
    final suffix = ((DateTime.now().millisecondsSinceEpoch ~/ 1000) % 100000)
        .toString()
        .padLeft(5, '0');
    return '#HA-2026-$suffix';
  }

  static void updateCaseStatus(String id, String newStatus, {String? remark}) {
    final list = List<Map<String, String>>.from(cases.value);
    final idx = list.indexWhere((c) => c['id'] == id);
    if (idx != -1) {
      final updated = Map<String, String>.from(list[idx]);
      updated['status'] = newStatus;
      if (remark != null && remark.trim().isNotEmpty) {
        updated['remark'] = remark.trim();
      }
      list[idx] = updated;
      cases.value = list;
    }
    FirestoreService().updateCaseStatus(id, newStatus, remark: remark);
  }

  static void resolveAlert(String id) {
    final list = List<Map<String, String>>.from(emergencyAlerts.value);
    final idx = list.indexWhere((a) => a['id'] == id);
    if (idx != -1) {
      final updated = Map<String, String>.from(list[idx]);
      updated['status'] = 'Resolved';
      list[idx] = updated;
      emergencyAlerts.value = list;
    }
    FirestoreService().resolveEmergencyAlert(id);
  }
}
