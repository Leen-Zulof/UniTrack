import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:unitrack_project/SignIn.dart';
import 'package:unitrack_project/app_theme.dart';
import 'package:unitrack_project/language_provider.dart';
import 'package:unitrack_project/homePage.dart';
import 'package:unitrack_project/menuTasksPage.dart';
import 'package:unitrack_project/profilePage.dart';
import 'package:unitrack_project/unitrack.dart';
import 'SignUp.dart';
import 'forgot_password.dart';
import 'package:provider/provider.dart';
import 'notifications.dart';
import 'addSchedulePage.dart';
import 'addPage.dart';
import 'gpaCalculator.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart'; 
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await Firebase.initializeApp(); 
  
  tz.initializeTimeZones();
  
  tz.setLocalLocation(tz.getLocation('Asia/Amman'));
  await Notifications.initialize();

  runApp(
    // 2. UPDATED TO MULTIPROVIDER
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: MainApp(),
    ),
  );
}

final GlobalKey<NavigatorState> NavigatorKey = GlobalKey<NavigatorState>();

class MainApp extends StatelessWidget {
  MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    
    return MaterialApp(
      navigatorKey: NavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: themeProvider.themeData,
      locale: langProvider.currentLocale,
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      routes: {
        'home' : (context) => HomePage(),
        'signIn': (context) => SignIn(),
        'signUp' : (context) => SignUp(),
        'forgotPass' : (context) => forgot_pass(),
        'unitrack' : (context) => UniTrack(),
        'menuTasks' : (context) => MenuTasksPage(),
        'profilePage' : (context) => ProfilePage(),
        'homePage' : (context) => HomePage(),
        'addSchedulePage' : (context) => AddSchedulePage(),
        'addPage' : (context) => AddPage(),
        'gpaCalculator' : (context) => GpaCalculatorScreen(),
      },
      home: SignIn(),
    );
  }
}