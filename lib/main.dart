import 'package:flutter/material.dart';
import 'dart:async';
import 'package:ragehayat/data/app_state.dart';
import 'screens/A1Emptyrequests.dart';
import 'screens/A2Nodonorsfound.dart';
import 'screens/A3Nointernet.dart';
import 'screens/Accepted.dart';
import 'screens/Badges.dart';
import 'screens/BWelcome.dart';
import 'screens/Certificate.dart';
import 'screens/Cooldown.dart';
import 'screens/Createrequest.dart';
import 'screens/CWelcome.dart';
import 'screens/Donationcomplete.dart';
import 'screens/Donationhistory.dart';
import 'screens/Donordetails.dart';
import 'screens/Donorofthemonth.dart';
import 'screens/Editprofile.dart';
import 'screens/Extendclosedialog.dart';
import 'screens/Helpandpolicies.dart';
import 'screens/Home.dart';
import 'screens/Hospitalselector.dart';
import 'screens/Incomingalert.dart';
import 'screens/Language.dart';
import 'screens/Login.dart';
import 'screens/Myrequests.dart';
import 'screens/Nearbyrequests.dart';
import 'screens/Notifications.dart';
import 'screens/Otp.dart';
import 'screens/Permissions.dart';
import 'screens/Profile.dart';
import 'screens/Profilesetup.dart';
import 'screens/Requestdetails.dart';
import 'screens/Requestsubmitted.dart';
import 'screens/Requesttracking.dart';
import 'screens/Settings.dart';
import 'screens/Welcome.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(state: _appState, child: _buildApp());
  }

  Widget _buildApp() {
    return MaterialApp(
      title: 'Rag-e-Hayat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFFFE8E8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFBB2B29)),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const Splash(),

        // Onboarding
        '/language': (_) => Language(),
        '/welcome': (_) => Welcome(),
        '/welcomeb': (_) => BWelcome(),
        '/welcomec': (_) => CWelcome(),
        '/login': (_) => Login(),
        '/otp': (_) => Otp(),
        '/profilesetup': (_) => Profilesetup(),
        '/permissions': (_) => Permissions(),

        // Home and requester
        '/home': (_) => Home(),
        '/createrequest': (_) => Createrequest(),
        '/hospitalselector': (_) => Hospitalselector(),
        '/requestsubmitted': (_) => Requestsubmitted(),
        '/myrequests': (_) => Myrequests(),
        '/requesttracking': (_) => Requesttracking(),
        '/donordetails': (_) => Donordetails(),
        '/extendclosedialog': (_) => Extendclosedialog(),

        // Donor
        '/incomingalert': (_) => Incomingalert(),
        '/requestdetails': (_) => Requestdetails(),
        '/accepted': (_) => Accepted(),
        '/nearbyrequests': (_) => Nearbyrequests(),
        '/cooldown': (_) => Cooldown(),
        '/donationcomplete': (_) => Donationcomplete(),

        // History and recognition
        '/donationhistory': (_) => Donationhistory(),
        '/badges': (_) => Badges(),
        '/certificate': (_) => Certificate(),
        '/donorofthemonth': (_) => Donorofthemonth(),

        // Profile and settings
        '/profile': (_) => Profile(),
        '/editprofile': (_) => Editprofile(),
        '/notifications': (_) => Notifications(),
        '/settings': (_) => Settings(),
        '/helpandpolicies': (_) => Helpandpolicies(),

        // Extra states
        '/emptyrequests': (_) => A1Emptyrequests(),
        '/nodonorsfound': (_) => A2Nodonorsfound(),
        '/nointernet': (_) => A3Nointernet(),
      },
    );
  }
}

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Go to the Language screen after 2 seconds
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/language');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF530404),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/Blood drop brand mark.png', width: 128),
            const SizedBox(height: 16),
            const Text(
              'Rag-e-Hayat',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'The vein of life',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                letterSpacing: 2.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
