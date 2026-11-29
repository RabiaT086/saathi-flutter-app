import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../app_state.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import 'welcome_screen.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'admin_dashboard_screen.dart';

/// AuthGate listens to Firebase auth state changes in real time.
/// - If the user is authenticated:
///   - admins (users/{uid}.role == 'admin') route to [AdminDashboardScreen]
///   - normal students route to [MainShell]
/// - If the user is not authenticated:
///   - On the very first app launch (before onboarding is completed): routes to [WelcomeScreen].
///   - Otherwise (including after logout): routes to [LoginScreen].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Widget _loadingScaffold(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: c.primary,
              child: const Icon(
                Icons.verified_user_outlined,
                color: Colors.white,
                size: 36,
              ),
            ),
            const SizedBox(height: 24),
            CircularProgressIndicator(
              color: c.primary,
              strokeWidth: 2.5,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // While Firebase is checking persisted authentication state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loadingScaffold(context);
        }

        // If authenticated user exists, check role for Admin vs Student shell
        final user = snapshot.data;
        if (snapshot.hasData && user != null) {
          return FutureBuilder<Map<String, dynamic>?>(
            future: FirestoreService().getUserProfile(user.uid),
            builder: (context, profileSnap) {
              if (profileSnap.connectionState == ConnectionState.waiting) {
                return _loadingScaffold(context);
              }
              if (profileSnap.data?['role'] == 'admin') {
                return const AdminDashboardScreen();
              }
              return const MainShell();
            },
          );
        }

        // Signed-out user: show Welcome/Onboarding only on the very first launch,
        // otherwise go straight to LoginScreen.
        if (!AppState.hasSeenOnboarding) {
          return const WelcomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
