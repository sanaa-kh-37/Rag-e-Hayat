import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_core/firebase_core.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/auth_service.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/run_task.dart';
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
import 'screens/Permissions.dart';
import 'screens/Profile.dart';
import 'screens/Profilesetup.dart';
import 'screens/Register.dart';
import 'screens/Requestdetails.dart';
import 'screens/Requestsubmitted.dart';
import 'screens/Requesttracking.dart';
import 'screens/Settings.dart';
import 'screens/Welcome.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Reads android/app/google-services.json
  await Firebase.initializeApp();
  // Always use live data, so nothing old shows when the phone is offline
  firestore.FirebaseFirestore.instance.settings =
  const firestore.Settings(persistenceEnabled: false);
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

  /// Some screens need data passed to them. Without it, show the home screen.
  static Widget _needs<T>(BuildContext context, Widget screen) =>
      ModalRoute.of(context)?.settings.arguments is T ? screen : const Home();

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
      // Shows a loading overlay on every screen while a task is running
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          child!,
          if (AppScope.of(context).busy)
            const ColoredBox(
              color: Color(0x40000000),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFBB2B29)),
              ),
            ),
        ],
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
        '/register': (_) => const Register(),
        '/profilesetup': (_) => Profilesetup(),
        '/permissions': (_) => Permissions(),

        // Home and requester
        '/home': (_) => const Home(),
        '/createrequest': (_) => Createrequest(),
        '/hospitalselector': (_) => Hospitalselector(),
        '/requestsubmitted': (context) =>
            _needs<BloodRequest>(context, const Requestsubmitted()),
        '/myrequests': (_) => const Myrequests(),
        '/requesttracking': (context) => _needs<BloodRequest>(
            context, const Requesttracking()),
        '/donordetails': (_) => Donordetails(),
        '/extendclosedialog': (_) => Extendclosedialog(),

        // Donor
        '/incomingalert': (context) =>
            _needs<BloodRequest>(context, const Incomingalert()),
        '/requestdetails': (context) =>
            _needs<BloodRequest>(context, const Requestdetails()),
        '/accepted': (context) =>
            _needs<BloodRequest>(context, const Accepted()),
        '/nearbyrequests': (_) => const Nearbyrequests(),
        '/cooldown': (_) => Cooldown(),
        '/donationcomplete': (context) =>
            _needs<Donation>(context, const Donationcomplete()),

        // History and recognition
        '/donationhistory': (_) => Donationhistory(),
        '/badges': (_) => Badges(),
        '/certificate': (_) => Certificate(),
        '/donorofthemonth': (_) => Donorofthemonth(),

        // Profile and settings
        '/profile': (_) => Profile(),
        '/editprofile': (_) => Editprofile(),
        '/notifications': (_) => const Notifications(),
        '/settings': (_) => Settings(),
        '/helpandpolicies': (_) => Helpandpolicies(),

        // Extra states
        '/emptyrequests': (_) => A1Emptyrequests(),
        '/nodonorsfound': (context) =>
            _needs<BloodRequest>(context, const A2Nodonorsfound()),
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
    _timer = Timer(const Duration(seconds: 2), _start);
  }

  /// Logged-in users go straight in. Everyone else starts at Language.
  Future<void> _start() async {
    if (!AuthService.isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/language');
      return;
    }
    final app = AppScope.read(context);
    var route = '/nointernet';
    try {
      await app.load();
      route = startRoute(app);
    } catch (error) {
      debugPrint('Could not load the account: $error');
    }
    if (mounted) Navigator.pushReplacementNamed(context, route);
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
