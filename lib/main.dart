import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/login_screen.dart';
import 'services/auth_service.dart';
///import 'screens/home_screen.dart';
import 'services/user_service.dart';

import 'screens/student_navigation_screen.dart';
import 'screens/admin/admin_navigation_screen.dart';


Future<void> main() async {
  // prepares fluuter before the async call happens
  WidgetsFlutterBinding.ensureInitialized();
  // establish firebase connection
  await Firebase.initializeApp(
    // slects the platform teh app is runnig on
    options: DefaultFirebaseOptions.currentPlatform,
  );
//starts the app after firebase is ready
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of the application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ogandams',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF426B55),
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
/// Determines which screen the user should see based on authentication.
class AuthGate extends StatelessWidget {
  /// Creates the authentication gate.
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        /// Displays a loading indicator while checking authentication.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Displays an error if authentication cannot be checked.
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Unable to verify your account.'),
            ),
          );
        }

        final user = snapshot.data;

        // Sends users who are not signed in to the login screen.
        if (user == null) {
          return const LoginScreen();
        }

        // Checks whether the authenticated user has admin access.
        return FutureBuilder<bool>(
          future: UserService().isAdmin(user.uid),
          builder: (context, roleSnapshot) {
            // Waits for the user's role to load.
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            // Displays an error if the role check fails.
            if (roleSnapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text('Unable to verify account permissions.'),
                ),
              );
            }

            // Sends administrators to the admin dashboard.
            if (roleSnapshot.data == true) {
              return const AdminNavigationScreen();
            }

            return const StudentNavigationScreen();


            // Sends regular users to the student home screen.

          },
        );
      },
    );
  }
}