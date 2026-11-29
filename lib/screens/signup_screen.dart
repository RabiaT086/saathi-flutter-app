import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/supabase_service.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final seatNoController = TextEditingController();
  final departmentController = TextEditingController();
  final emergencyNameController = TextEditingController();
  final emergencyNumberController = TextEditingController();

  String? selectedShift;
  String? selectedSemester;

  final List<String> shifts = const ['Morning', 'Evening'];
  final List<String> semesters = const ['1', '2', '3', '4', '5', '6', '7', '8'];

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool _isLoading = false;

  final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}$');
  final phoneRegex = RegExp(r'^(?:\+92|0092|0)?3[0-9]{9}$');

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    seatNoController.dispose();
    departmentController.dispose();
    emergencyNameController.dispose();
    emergencyNumberController.dispose();
    super.dispose();
  }

  Future<void> createAccount() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    final seatNo = seatNoController.text.trim();
    final department = departmentController.text.trim();
    final emergencyNumber = emergencyNumberController.text.trim();

    // Validation checks
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name.')),
      );
      return;
    }

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    if (password.isEmpty || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters long.')),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }

    if (seatNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your student enrollment number.')),
      );
      return;
    }

    if (department.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your department.')),
      );
      return;
    }

    if (selectedShift == null || selectedShift!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your shift.')),
      );
      return;
    }

    if (selectedSemester == null || selectedSemester!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your semester.')),
      );
      return;
    }

    if (emergencyNumber.isNotEmpty && !phoneRegex.hasMatch(emergencyNumber.replaceAll(RegExp(r'\s+|-'), ''))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid emergency phone number (e.g., 03001234567).')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential = await AuthService().signUpWithEmailAndPassword(
        email: email,
        password: password,
        displayName: name,
      );

      final user = credential.user;
      if (user != null) {
        // Ensure auth ID token is fresh before writing to Firestore
        await user.getIdToken(true);
        final emergencyName = emergencyNameController.text.trim();
        try {
          // Save user profile in Cloud Firestore
          await FirestoreService().saveUserProfile(
            uid: user.uid,
            fullName: name,
            email: email,
            seatNo: seatNo,
            department: department,
            shift: selectedShift,
            semester: selectedSemester,
            emergencyName: emergencyName,
            emergencyPhone: emergencyNumber,
          );
        } catch (firestoreError) {
          // Roll back orphaned Auth user so retrying signup doesn't hit email-already-in-use
          try {
            await user.delete();
          } catch (_) {
            await AuthService().signOut();
          }
          rethrow;
        }

        // Save initial emergency contact under users/{uid}/emergency_contacts
        if (emergencyName.isNotEmpty || emergencyNumber.isNotEmpty) {
          try {
            await FirestoreService().addEmergencyContact(
              uid: user.uid,
              name: emergencyName.isNotEmpty ? emergencyName : 'Emergency Contact',
              relation: 'Emergency Contact',
              phone: emergencyNumber,
            );
          } catch (contactError) {
            debugPrint('SignupScreen: initial emergency contact save failed: $contactError');
          }
        }

        // Background sync to Supabase (if configured)
        SupabaseService.signUpStudent(
          email: email,
          password: password,
          fullName: name,
          seatNo: seatNo,
          emergencyName: emergencyName,
          emergencyPhone: emergencyNumber,
        ).ignore();
      }

      await AppState.markOnboardingSeen();
      // Sign out newly created user so they log in cleanly from LoginScreen
      await AuthService().signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully! Please log in.'),
          backgroundColor: Colors.green,
        ),
      );
      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      });
    } catch (e) {
      if (mounted) {
        final message = AuthService.getFriendlyErrorMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _label(BuildContext context, String text) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(fontWeight: FontWeight.w600, color: c.textPrimary)),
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
          appBar: AppBar(
            backgroundColor: c.background,
            elevation: 0,
            title: Text(AppText.of(context, 'join_saathi'), style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppText.of(context, 'signup_subtitle'),
                    style: TextStyle(fontSize: 14, color: c.textSecondary),
                  ),
                  const SizedBox(height: 25),

                  _label(context, AppText.of(context, 'full_name')),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Areesha Naz'),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'university_email')),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: 'name@fuuast.edu.pk', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'password')),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      hintText: AppText.of(context, 'at_least_6_chars'),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'confirm_password')),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: obscureConfirmPassword,
                    decoration: InputDecoration(
                      hintText: AppText.of(context, 'reenter_password'),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureConfirmPassword = !obscureConfirmPassword;
                          });
                        },
                        icon: Icon(obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'seat_no')),
                  TextField(
                    controller: seatNoController,
                    decoration: const InputDecoration(hintText: 'e.g. FUU-CS-2022-114', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'department')),
                  TextField(
                    controller: departmentController,
                    decoration: InputDecoration(
                      hintText: AppText.of(context, 'department_hint'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'shift')),
                  DropdownButtonFormField<String>(
                    initialValue: selectedShift,
                    dropdownColor: c.surface,
                    decoration: InputDecoration(
                      hintText: AppText.of(context, 'select_shift'),
                      border: const OutlineInputBorder(),
                    ),
                    items: shifts
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (value) => setState(() => selectedShift = value),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'semester')),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSemester,
                    dropdownColor: c.surface,
                    decoration: InputDecoration(
                      hintText: AppText.of(context, 'select_semester'),
                      border: const OutlineInputBorder(),
                    ),
                    items: semesters
                        .map((s) => DropdownMenuItem(value: s, child: Text('Semester $s')))
                        .toList(),
                    onChanged: (value) => setState(() => selectedSemester = value),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'emergency_contact_name')),
                  TextField(
                    controller: emergencyNameController,
                    decoration: InputDecoration(hintText: AppText.of(context, 'relation_hint'), border: const OutlineInputBorder()),
                  ),
                  const SizedBox(height: 18),

                  _label(context, AppText.of(context, 'emergency_contact_number')),
                  TextField(
                    controller: emergencyNumberController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(hintText: '0300 1234567', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : createAccount,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : Text(AppText.of(context, 'create_account'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(color: c.textSecondary, fontSize: 14),
                          children: [
                            TextSpan(text: AppText.of(context, 'already_registered')),
                            TextSpan(
                              text: AppText.of(context, 'login'),
                              style: TextStyle(color: c.primary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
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
