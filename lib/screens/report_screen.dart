import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../data_store.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedType;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final locationController = TextEditingController();
  final descriptionController = TextEditingController();
  final additionalInfoController = TextEditingController();

  final List<PlatformFile> _attachedFiles = [];
  bool _isSubmitting = false;

  final List<String> harassmentTypes = [
    'Verbal Harassment',
    'Physical Harassment',
    'Cyber Harassment',
    'Sexual Harassment',
    'Bullying',
    'Stalking',
    'Other',
  ];

  @override
  void dispose() {
    locationController.dispose();
    descriptionController.dispose();
    additionalInfoController.dispose();
    super.dispose();
  }

  String _dateLabel(BuildContext context) {
    if (selectedDate == null) return AppText.of(context, 'select_date');
    return '${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}';
  }

  String _timeLabel(BuildContext context) {
    if (selectedTime == null) return AppText.of(context, 'select_time');
    return selectedTime!.format(context);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  Future<void> _pickFiles(FileType type, [List<String>? extensions]) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: extensions,
        allowMultiple: true,
      );
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          for (final file in result.files) {
            if (!_attachedFiles.any((f) => f.name == file.name)) {
              _attachedFiles.add(file);
            }
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${result.files.length} file(s) attached successfully.'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not attach file: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _removeFile(int index) {
    setState(() {
      _attachedFiles.removeAt(index);
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return 'Unknown size';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _getFileIcon(String? ext) {
    final e = (ext ?? '').toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(e)) return Icons.image;
    if (['mp4', 'mov', 'avi', 'mkv'].contains(e)) return Icons.videocam;
    if (['mp3', 'wav', 'm4a', 'aac'].contains(e)) return Icons.audiotrack;
    if (['pdf'].contains(e)) return Icons.picture_as_pdf;
    return Icons.insert_drive_file;
  }

  String _getEvidenceType(String? ext) {
    final e = (ext ?? '').toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(e)) return 'Image';
    if (['mp4', 'mov', 'avi', 'mkv'].contains(e)) return 'Video';
    if (['mp3', 'wav', 'm4a', 'aac'].contains(e)) return 'Audio';
    return 'Document';
  }

  Future<void> _submitReport() async {
    if (selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the type of harassment.')),
      );
      return;
    }

    final location = locationController.text.trim();
    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the location of the incident.')),
      );
      return;
    }

    final description = descriptionController.text.trim();
    if (description.isEmpty || description.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a detailed description (at least 10 characters).')),
      );
      return;
    }

    final currentUser = AuthService().currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to submit a complaint.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final dateText = selectedDate != null
          ? '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')} ${selectedTime?.format(context) ?? ''}'
          : DateTime.now().toString().substring(0, 16);

      final profileName = (DataStore.userProfile.value?['fullName'] ?? '').toString().trim();
      final studentName = profileName.isNotEmpty
          ? profileName
          : (currentUser.displayName != null && currentUser.displayName!.trim().isNotEmpty)
              ? currentUser.displayName!.trim()
              : (currentUser.email ?? 'Student');

      final newId = DataStore.generateCaseId();

      // 1. Upload evidence files to Firebase Cloud Storage
      List<String> storedAttachments = _attachedFiles.map((f) => f.name).toList();
      if (_attachedFiles.isNotEmpty) {
        final uploadedUrls = await StorageService().uploadMultipleFiles(
          files: _attachedFiles,
          caseId: newId,
        );
        if (uploadedUrls.isNotEmpty) {
          storedAttachments = uploadedUrls;
        }
      }

      // 2. Save complaint to Cloud Firestore with current user's uid
      await FirestoreService().submitComplaint(
        caseId: newId,
        type: selectedType!,
        date: dateText,
        location: location,
        description: description,
        additionalInfo: additionalInfoController.text.trim(),
        student: studentName,
        studentUid: currentUser.uid,
        attachmentNames: storedAttachments,
      );

      // 3. Save attached evidence records under users/{uid}/evidence
      final now = DateTime.now();
      final shortDate = '${now.month}/${now.day}/${now.year}';
      for (int i = 0; i < _attachedFiles.length; i++) {
        final file = _attachedFiles[i];
        final url = i < storedAttachments.length ? storedAttachments[i] : file.name;
        await FirestoreService().saveEvidenceFile(
          uid: currentUser.uid,
          caseId: newId,
          name: file.name,
          size: _formatFileSize(file.size),
          type: _getEvidenceType(file.extension),
          date: shortDate,
          url: url,
        );
      }

      // Optional background sync to Supabase
      SupabaseService.submitComplaint(
        caseId: newId,
        type: selectedType!,
        date: dateText,
        location: location,
        description: description,
        additionalInfo: additionalInfoController.text.trim(),
        student: studentName,
        attachmentNames: storedAttachments,
      ).ignore();

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Text('Complaint Submitted'),
            ],
          ),
          content: Text(
            'Your complaint has been registered securely.\n\nCase ID: $newId\n\nYou can track updates and committee remarks in "My Cases".',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.of(ctx).primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission error: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _label(BuildContext context, String text) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 18),
      child: Text(text, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
    );
  }

  Widget _uploadTile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    final c = AppColors.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: c.softTealSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Icon(icon, color: c.primary, size: 26),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.textPrimary)),
            ],
          ),
        ),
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
              child: Form(
                key: _formKey,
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
                              Text(
                                AppText.of(context, 'report_harassment'),
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                AppText.of(context, 'confidential_form'),
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    _label(context, AppText.of(context, 'harassment_type')),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      dropdownColor: c.surface,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: AppText.of(context, 'select_harassment_type'),
                      ),
                      items: harassmentTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                      onChanged: (value) => setState(() => selectedType = value),
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label(context, AppText.of(context, 'date')),
                              InkWell(
                                onTap: _pickDate,
                                child: InputDecorator(
                                  decoration: const InputDecoration(border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today_outlined)),
                                  child: Text(_dateLabel(context), style: TextStyle(color: selectedDate == null ? c.textMuted : c.textPrimary)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label(context, AppText.of(context, 'time')),
                              InkWell(
                                onTap: _pickTime,
                                child: InputDecorator(
                                  decoration: const InputDecoration(border: OutlineInputBorder(), suffixIcon: Icon(Icons.access_time)),
                                  child: Text(_timeLabel(context), style: TextStyle(color: selectedTime == null ? c.textMuted : c.textPrimary)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    _label(context, AppText.of(context, 'location')),
                    TextField(
                      controller: locationController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: AppText.of(context, 'location_hint'),
                      ),
                    ),

                    _label(context, AppText.of(context, 'description_incident')),
                    TextField(
                      controller: descriptionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: AppText.of(context, 'description_hint'),
                      ),
                    ),

                    _label(context, AppText.of(context, 'additional_info')),
                    TextField(
                      controller: additionalInfoController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: AppText.of(context, 'additional_info_hint'),
                      ),
                    ),

                    _label(context, AppText.of(context, 'evidence_attachment')),
                    Row(
                      children: [
                        _uploadTile(
                          context,
                          Icons.image_outlined,
                          AppText.of(context, 'upload_photo'),
                          () => _pickFiles(FileType.image),
                        ),
                        _uploadTile(
                          context,
                          Icons.videocam_outlined,
                          AppText.of(context, 'upload_video'),
                          () => _pickFiles(FileType.video),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _uploadTile(
                          context,
                          Icons.mic_none_outlined,
                          AppText.of(context, 'upload_audio'),
                          () => _pickFiles(FileType.audio),
                        ),
                        _uploadTile(
                          context,
                          Icons.description_outlined,
                          AppText.of(context, 'upload_document'),
                          () => _pickFiles(FileType.custom, ['pdf', 'doc', 'docx', 'txt']),
                        ),
                      ],
                    ),

                    if (_attachedFiles.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Attached Files (${_attachedFiles.length})',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: c.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _attachedFiles.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 6),
                        itemBuilder: (context, idx) {
                          final file = _attachedFiles[idx];
                          final size = file.size;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: c.border),
                            ),
                            child: Row(
                              children: [
                                Icon(_getFileIcon(file.extension), color: c.primary, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: c.textPrimary)),
                                      Text(_formatFileSize(size), style: TextStyle(fontSize: 11, color: c.textMuted)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.close, size: 20, color: c.danger),
                                  onPressed: () => _removeFile(idx),
                                  tooltip: 'Remove',
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitReport,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : Text(
                                AppText.of(context, 'submit_complaint'),
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
