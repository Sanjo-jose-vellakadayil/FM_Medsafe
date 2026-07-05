import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';
import 'package:fm_mobile_app/login/sign_in.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fm_mobile_app/dash_board.dart';

class CustomSplashScreen extends StatefulWidget {
  const CustomSplashScreen({super.key});

  @override
  State<CustomSplashScreen> createState() => _CustomSplashScreenState();
}

class _CustomSplashScreenState extends State<CustomSplashScreen> {
  @override
  void initState() {
    super.initState();
    // Logic moved to AuthCheckWrapper
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      splash: Image.asset("assets/images/Welcome_page.png"),
      nextScreen: AuthCheckWrapper(),
      duration: 2000,
      splashTransition: SplashTransition.fadeTransition,
      splashIconSize: 1000,
    );
  }
}

class AuthCheckWrapper extends StatefulWidget {
  const AuthCheckWrapper({super.key});

  @override
  State<AuthCheckWrapper> createState() => _AuthCheckWrapperState();
}

class _AuthCheckWrapperState extends State<AuthCheckWrapper> {

  @override
  void initState() {
    super.initState();
    _decideNavigation();
  }

  Future<void> _decideNavigation() async {
    // 1. Init DB (Critical for Dashboard)
    await initLocalDatabase();

    // 2. Check Session
    final session = await getUserSession();

    if (session != null) {
      if (!mounted) return;
      // 3. Sync if online (Background)
      _syncInBackground();

      // 4. Navigate to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => DashBoard(
                userName: session['name']!,
                userEmail: session['email']!,
              ),
        ),
      );
    } else {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SignIn()),
      );
    }
  }

  Future<void> _syncInBackground() async {
    try {
      final List<ConnectivityResult> connectivityResult =
          await (Connectivity().checkConnectivity());
      if (!connectivityResult.contains(ConnectivityResult.none)) {
        await fetchAndStoreData();
      }
    } catch (e) {
      debugPrint("Background sync failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: CircularProgressIndicator(color: Color(0xFFFFAB24))),
    );
  }
}
