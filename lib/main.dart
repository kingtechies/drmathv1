import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'module/game.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const JayMathGameApp());
}

class JayMathGameApp extends StatefulWidget {
  const JayMathGameApp({Key? key}) : super(key: key);

  @override
  State<JayMathGameApp> createState() => _JayMathGameAppState();
}

class _JayMathGameAppState extends State<JayMathGameApp> {
  bool loadedProfile = false;

  @override
  void initState() {
    super.initState();
    _setupProfile();
  }

  Future<void> _setupProfile() async {
    final prefs = await SharedPreferences.getInstance();
    // Ensure user profile is created with welcome lives if not present
    if (!prefs.containsKey('lives')) await prefs.setInt('lives', 2);
    if (!prefs.containsKey('coins')) await prefs.setInt('coins', 0);
    if (!prefs.containsKey('score')) await prefs.setInt('score', 0);
    if (!prefs.containsKey('level')) await prefs.setInt('level', 1);
    if (!prefs.containsKey('subLevel')) await prefs.setInt('subLevel', 1);
    if (!prefs.containsKey('beastModeUnlocked')) await prefs.setBool('beastModeUnlocked', false);
    setState(() => loadedProfile = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jay Math Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        brightness: Brightness.dark,
        fontFamily: 'Montserrat',
        scaffoldBackgroundColor: const Color(0xFF094F92),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: loadedProfile
          ? const GameScreen()
          : const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Colors.amber,
                ),
              ),
            ),
    );
  }
}