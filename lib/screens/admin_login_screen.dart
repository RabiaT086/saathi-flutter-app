import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../app_state.dart';
import '../data_store.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> with SingleTickerProviderStateMixin {
  late TabController tabController;

  // Login fields
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final loginAuthorityIdController = TextEditingController();
  bool loginPasswordHidden = true;
  bool isLoggingIn = false;

  // Sign up fields
  final signupNameController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupAuthorityIdController = TextEditingController();
  final signupDeptController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final signupConfirmController = TextEditingController();
  bool signupPasswordHidden = true;
  bool signupConfirmHidden = true;
  bool isSigningUp = false;

  final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}$');

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    loginEmailController.text = 'admin@fuuast.edu.pk';
    loginAuthorityIdController.text = 'AUTH-7821';
    loginPasswordController.text = 'admin123';
  }

  @override
  void dispose() {
    tabController.dispose();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    loginAuthorityIdController.dispose();
    signupNameController.dispose();
    signupEmailController.dispose();
    signupAuthorityIdController.dispose();
    signupDeptController.dispose();
    signupPasswordController.dispose();
    signupConfirmController.dispose();
    super.dispose();
  }

  Future<void> handleLogin() async {
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text.trim();

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid official email address.')),
      );
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your password.')),
      );
      return;
    }

    setState(() => isLoggingIn = true);

    try {
      UserCredential credential;
      try {
        credential = await AuthService().signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } on FirebaseAuthException catch (authErr) {
        // If the default authority account doesn't exist in Firebase Auth yet, provision it once
        if (email.toLowerCase() == 'admin@fuuast.edu.pk' &&
            password.length >= 6 &&
            (authErr.code == 'user-not-found' || authErr.code == 'invalid-credential')) {
          credential = await AuthService().signUpWithEmailAndPassword(
            email: email,
            password: password,
            displayName: 'Authority Admin',
          );
        } else {
          rethrow;
        }
      }

      final user = credential.user;
      if (user != null) {
        await user.getIdToken(true);
        final existing = await FirestoreService().getUserProfile(user.uid);
        if (existing == null || existing['role'] != 'admin') {
          await FirestoreService().saveUserProfile(
            uid: user.uid,
            fullName: (existing?['fullName'] ?? '').toString().trim().isNotEmpty
                ? existing!['fullName'].toString()
                : (user.displayName ?? 'Authority User'),
            email: email,
            seatNo: loginAuthorityIdController.text.trim(),
            role: 'admin',
          );
        }
        await AppState.markOnboardingSeen();
        await DataStore.reloadForCurrentUser();
      }

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Admin login error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthService.getFriendlyErrorMessage(e)),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoggingIn = false);
      }
    }
  }

  Future<void> handleSignup() async {
    final name = signupNameController.text.trim();
    final email = signupEmailController.text.trim();
    final password = signupPasswordController.text.trim();
    final confirm = signupConfirmController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name.')),
      );
      return;
    }

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid official email address.')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters long.')),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match.')),
      );
      return;
    }

    setState(() => isSigningUp = true);

    try {
      final credential = await AuthService().signUpWithEmailAndPassword(
        email: email,
        password: password,
        displayName: 'Authority - $name',
      );
      final user = credential.user;
      if (user != null) {
        await user.getIdToken(true);
        try {
          await FirestoreService().saveUserProfile(
            uid: user.uid,
            fullName: name,
            email: email,
            seatNo: signupAuthorityIdController.text.trim(),
            department: signupDeptController.text.trim(),
            role: 'admin',
          );
        } catch (firestoreErr) {
          try {
            await user.delete();
          } catch (_) {
            await AuthService().signOut();
          }
          rethrow;
        }
        await AppState.markOnboardingSeen();
        await DataStore.reloadForCurrentUser();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authority account created! Welcome to Dashboard.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Admin signup error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthService.getFriendlyErrorMessage(e)),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSigningUp = false);
      }
    }
  }

  void showForgotPassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot Password'),
        content: const Text('Password reset instructions will be sent to your registered authority email once the backend is connected.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  InputDecoration fieldDecoration(BuildContext context, String hint, {Widget? suffixIcon}) {
    final c = AppColors.of(context);
    final isDark = AppColors.isDarkContext(context);
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: c.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: isDark ? BorderSide(color: c.border) : BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: isDark ? BorderSide(color: c.border) : BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: c.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.shield_outlined, color: Colors.white, size: 34),
                ),
              ),
              const SizedBox(height: 14),
              Text('Authority Portal', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.textPrimary)),
              const SizedBox(height: 4),
              Text('For campus security & anti-harassment committee', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: c.textMuted)),
              const SizedBox(height: 24),

              // Tab bar
              Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: TabBar(
                  controller: tabController,
                  indicator: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(12)),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: c.textPrimary,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Login'),
                    Tab(text: 'Sign Up'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                height: 520,
                child: TabBarView(
                  controller: tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    // LOGIN TAB
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          TextField(controller: loginAuthorityIdController, decoration: fieldDecoration(context, 'Authority ID')),
                          const SizedBox(height: 12),
                          TextField(
                            controller: loginEmailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: fieldDecoration(context, 'Official Email'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: loginPasswordController,
                            obscureText: loginPasswordHidden,
                            decoration: fieldDecoration(
                              context,
                              'Password',
                              suffixIcon: IconButton(
                                icon: Icon(loginPasswordHidden ? Icons.visibility_off : Icons.visibility, color: c.textMuted),
                                onPressed: () => setState(() => loginPasswordHidden = !loginPasswordHidden),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(onPressed: showForgotPassword, child: const Text('Forgot password?')),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isLoggingIn ? null : handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: c.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: isLoggingIn
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // SIGN UP TAB
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          TextField(controller: signupNameController, decoration: fieldDecoration(context, 'Full Name')),
                          const SizedBox(height: 12),
                          TextField(controller: signupAuthorityIdController, decoration: fieldDecoration(context, 'Authority ID')),
                          const SizedBox(height: 12),
                          TextField(
                            controller: signupEmailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: fieldDecoration(context, 'Official Email'),
                          ),
                          const SizedBox(height: 12),
                          TextField(controller: signupDeptController, decoration: fieldDecoration(context, 'Department / Designation')),
                          const SizedBox(height: 12),
                          TextField(
                            controller: signupPasswordController,
                            obscureText: signupPasswordHidden,
                            decoration: fieldDecoration(
                              context,
                              'Password',
                              suffixIcon: IconButton(
                                icon: Icon(signupPasswordHidden ? Icons.visibility_off : Icons.visibility, color: c.textMuted),
                                onPressed: () => setState(() => signupPasswordHidden = !signupPasswordHidden),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: signupConfirmController,
                            obscureText: signupConfirmHidden,
                            decoration: fieldDecoration(
                              context,
                              'Confirm Password',
                              suffixIcon: IconButton(
                                icon: Icon(signupConfirmHidden ? Icons.visibility_off : Icons.visibility, color: c.textMuted),
                                onPressed: () => setState(() => signupConfirmHidden = !signupConfirmHidden),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isSigningUp ? null : handleSignup,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: c.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: isSigningUp
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
