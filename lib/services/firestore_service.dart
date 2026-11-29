import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Centralized service for Cloud Firestore operations in Saathi App.
/// Handles User Profiles, Harassment Complaints, Emergency Alerts, and Status Updates.
class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseFirestore get instance => _firestore;

  // Collection references
  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _complaintsCol =>
      _firestore.collection('complaints');

  CollectionReference<Map<String, dynamic>> get _emergencyCol =>
      _firestore.collection('emergency_alerts');

  /// Save or update user profile document in Firestore: users/{uid}
  Future<void> saveUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required String seatNo,
    String? department,
    String? shift,
    String? semester,
    String? emergencyName,
    String? emergencyPhone,
    String role = 'student',
  }) async {
    try {
      final data = <String, dynamic>{
        'uid': uid,
        'userId': uid,
        'fullName': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'seatNo': seatNo.trim(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (department != null) data['department'] = department.trim();
      if (shift != null) data['shift'] = shift.trim();
      if (semester != null) data['semester'] = semester.trim();
      if (emergencyName != null) data['emergencyName'] = emergencyName.trim();
      if (emergencyPhone != null) data['emergencyPhone'] = emergencyPhone.trim();

      await _usersCol.doc(uid).set(data, SetOptions(merge: true));
      debugPrint('FirestoreService: Profile saved for uid $uid');
    } catch (e) {
      debugPrint('FirestoreService.saveUserProfile error: $e');
      rethrow;
    }
  }

  /// Update editable fields of user profile without overwriting role or createdAt
  Future<void> updateUserProfile({
    required String uid,
    String? fullName,
    String? email,
    String? seatNo,
    String? department,
    String? shift,
    String? semester,
    Map<String, bool>? safetySettings,
  }) async {
    try {
      final data = <String, dynamic>{
        'uid': uid,
        'userId': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (fullName != null) data['fullName'] = fullName.trim();
      if (email != null) data['email'] = email.trim().toLowerCase();
      if (seatNo != null) data['seatNo'] = seatNo.trim();
      if (department != null) data['department'] = department.trim();
      if (shift != null) data['shift'] = shift.trim();
      if (semester != null) data['semester'] = semester.trim();
      if (safetySettings != null) data['safetySettings'] = safetySettings;

      await _usersCol.doc(uid).set(data, SetOptions(merge: true));
      debugPrint('FirestoreService: Profile updated for uid $uid');
    } catch (e) {
      debugPrint('FirestoreService.updateUserProfile error: $e');
      rethrow;
    }
  }

  /// Get user profile by UID
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _usersCol.doc(uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint('FirestoreService.getUserProfile error: $e');
      return null;
    }
  }

  /// Stream user profile document in real time: users/{uid}
  Stream<Map<String, dynamic>?> streamUserProfile(String uid) {
    return _usersCol.doc(uid).snapshots().map((doc) {
      return doc.exists ? doc.data() : null;
    });
  }

  /// Submit a harassment complaint to Firestore: complaints/{caseId}
  Future<void> submitComplaint({
    required String caseId,
    required String type,
    required String date,
    required String location,
    required String description,
    String? additionalInfo,
    String? student,
    String? studentUid,
    List<String>? attachmentNames,
    String priority = 'MEDIUM',
    String status = 'Submitted',
  }) async {
    try {
      final uid = studentUid ?? '';
      await _complaintsCol.doc(caseId).set({
        'caseId': caseId,
        'type': type,
        'incidentDate': date,
        'location': location,
        'description': description,
        'additionalInfo': additionalInfo ?? '',
        'student': student ?? 'Confidential Student',
        'studentUid': uid,
        'userId': uid,
        'priority': priority,
        'status': status,
        'attachments': attachmentNames ?? [],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('FirestoreService: Complaint $caseId saved to Firestore');
    } catch (e) {
      debugPrint('FirestoreService.submitComplaint error: $e');
      rethrow;
    }
  }

  /// Save an evidence item under users/{uid}/evidence
  Future<void> saveEvidenceFile({
    required String uid,
    required String caseId,
    required String name,
    required String size,
    required String type,
    required String date,
    required String url,
  }) async {
    try {
      await _usersCol.doc(uid).collection('evidence').add({
        'userId': uid,
        'caseId': caseId,
        'name': name,
        'size': size,
        'type': type,
        'date': date,
        'url': url,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('FirestoreService.saveEvidenceFile error: $e');
    }
  }

  /// Stream evidence files belonging to a specific user: users/{uid}/evidence
  Stream<List<Map<String, dynamic>>> streamEvidenceFiles(String uid) {
    return _usersCol
        .doc(uid)
        .collection('evidence')
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return data;
      }).toList();
      list.sort((a, b) => _createdAtMillis(b).compareTo(_createdAtMillis(a)));
      return list;
    });
  }

  /// Stream notifications belonging to a specific user: users/{uid}/notifications
  Stream<List<Map<String, dynamic>>> streamNotifications(String uid) {
    return _usersCol
        .doc(uid)
        .collection('notifications')
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return data;
      }).toList();
      list.sort((a, b) => _createdAtMillis(b).compareTo(_createdAtMillis(a)));
      return list;
    });
  }

  /// Add a notification for a specific user: users/{uid}/notifications
  Future<void> addNotification({
    required String uid,
    required String title,
    required String message,
    String? caseId,
  }) async {
    try {
      await _usersCol.doc(uid).collection('notifications').add({
        'userId': uid,
        'title': title,
        'message': message,
        'caseId': caseId ?? '',
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('FirestoreService.addNotification error: $e');
    }
  }

  /// Update complaint investigation status and remarks
  Future<void> updateCaseStatus(
    String caseId,
    String newStatus, {
    String? remark,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (remark != null && remark.isNotEmpty) {
        updateData['remark'] = remark;
      }
      await _complaintsCol.doc(caseId).update(updateData);
      debugPrint('FirestoreService: Case $caseId status updated to $newStatus');

      // Notify the student who owns this complaint
      final doc = await _complaintsCol.doc(caseId).get();
      final ownerUid = (doc.data()?['studentUid'] ?? doc.data()?['userId'] ?? '').toString();
      if (ownerUid.isNotEmpty) {
        await addNotification(
          uid: ownerUid,
          caseId: caseId,
          title: 'Case $caseId updated to $newStatus',
          message: (remark != null && remark.trim().isNotEmpty)
              ? remark.trim()
              : 'Your case status has been updated by the Anti-Harassment Committee.',
        );
      }
    } catch (e) {
      debugPrint('FirestoreService.updateCaseStatus error: $e');
    }
  }

  /// Trigger and record an Emergency SOS alert in Firestore: emergency_alerts/{alertId}
  Future<void> triggerEmergencyAlert({
    required String alertId,
    required String student,
    required String location,
    required String phone,
    String? mapsUrl,
    String? studentUid,
  }) async {
    try {
      await _emergencyCol.doc(alertId).set({
        'alertId': alertId,
        'student': student,
        'location': location,
        'phone': phone,
        'mapsUrl': mapsUrl ?? '',
        'studentUid': studentUid ?? '',
        'userId': studentUid ?? '',
        'status': 'Active',
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('FirestoreService: Emergency alert $alertId recorded in Firestore');
    } catch (e) {
      debugPrint('FirestoreService.triggerEmergencyAlert error: $e');
    }
  }

  /// Resolve an emergency alert
  Future<void> resolveEmergencyAlert(String alertId) async {
    try {
      await _emergencyCol.doc(alertId).update({
        'status': 'Resolved',
        'resolvedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('FirestoreService.resolveEmergencyAlert error: $e');
    }
  }

  /// Stream complaints in real-time.
  /// With [studentUid]: only that student's complaints.
  /// With null (admin only): all complaints.
  Stream<List<Map<String, dynamic>>> streamComplaints({String? studentUid}) {
    if (studentUid != null && studentUid.isNotEmpty) {
      return _complaintsCol
          .where('studentUid', isEqualTo: studentUid)
          .snapshots()
          .map((snapshot) {
        final list = snapshot.docs.map((doc) => doc.data()).toList();
        list.sort((a, b) => _createdAtMillis(b).compareTo(_createdAtMillis(a)));
        return list;
      });
    }
    return _complaintsCol.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => doc.data()).toList();
      list.sort((a, b) => _createdAtMillis(b).compareTo(_createdAtMillis(a)));
      return list;
    });
  }

  int _createdAtMillis(Map<String, dynamic> d) {
    final ts = d['createdAt'];
    if (ts is Timestamp) return ts.millisecondsSinceEpoch;
    return DateTime.now().millisecondsSinceEpoch; // write still pending
  }

  int _timestampMillis(Map<String, dynamic> d) {
    final ts = d['timestamp'] ?? d['createdAt'];
    if (ts is Timestamp) return ts.millisecondsSinceEpoch;
    return DateTime.now().millisecondsSinceEpoch;
  }

  /// Stream emergency alerts in real-time
  Stream<List<Map<String, dynamic>>> streamEmergencyAlerts() {
    return _emergencyCol.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) => doc.data()).toList();
      list.sort((a, b) => _timestampMillis(b).compareTo(_timestampMillis(a)));
      return list;
    });
  }

  // ---- Emergency Contacts: users/{uid}/emergency_contacts/{contactId} ----

  CollectionReference<Map<String, dynamic>> _emergencyContactsCol(String uid) =>
      _usersCol.doc(uid).collection('emergency_contacts');

  /// Stream emergency contacts for a user in real time.
  Stream<List<Map<String, dynamic>>> streamEmergencyContacts(String uid) {
    return _emergencyContactsCol(uid).snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return data;
      }).toList();
      list.sort((a, b) => _createdAtMillis(a).compareTo(_createdAtMillis(b)));
      return list;
    });
  }

  /// Fetch emergency contacts once from Firestore for the given user.
  Future<List<Map<String, dynamic>>> getEmergencyContacts(String uid) async {
    try {
      final snapshot = await _emergencyContactsCol(uid).get();
      final list = snapshot.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['id'] = doc.id;
        return data;
      }).toList();
      list.sort((a, b) => _createdAtMillis(a).compareTo(_createdAtMillis(b)));
      return list;
    } catch (e) {
      debugPrint('FirestoreService.getEmergencyContacts error: $e');
      rethrow;
    }
  }

  /// Add an emergency contact to users/{uid}/emergency_contacts.
  Future<String> addEmergencyContact({
    required String uid,
    required String name,
    required String relation,
    required String phone,
  }) async {
    try {
      final docRef = await _emergencyContactsCol(uid).add({
        'userId': uid,
        'name': name.trim(),
        'relation': relation.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('FirestoreService: Emergency contact ${docRef.id} added for $uid');
      return docRef.id;
    } catch (e) {
      debugPrint('FirestoreService.addEmergencyContact error: $e');
      rethrow;
    }
  }

  /// Update an existing emergency contact in users/{uid}/emergency_contacts/{contactId}.
  Future<void> updateEmergencyContact({
    required String uid,
    required String contactId,
    required String name,
    required String relation,
    required String phone,
  }) async {
    try {
      await _emergencyContactsCol(uid).doc(contactId).update({
        'name': name.trim(),
        'relation': relation.trim(),
        'phone': phone.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('FirestoreService: Emergency contact $contactId updated for $uid');
    } catch (e) {
      debugPrint('FirestoreService.updateEmergencyContact error: $e');
      rethrow;
    }
  }

  /// Delete an emergency contact from users/{uid}/emergency_contacts/{contactId}.
  Future<void> deleteEmergencyContact({
    required String uid,
    required String contactId,
  }) async {
    try {
      await _emergencyContactsCol(uid).doc(contactId).delete();
      debugPrint('FirestoreService: Emergency contact $contactId deleted for $uid');
    } catch (e) {
      debugPrint('FirestoreService.deleteEmergencyContact error: $e');
      rethrow;
    }
  }
}