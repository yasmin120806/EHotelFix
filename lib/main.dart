import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ehotelfix/firebase_options.dart';

import 'package:ehotelfix/login_page.dart';
import 'localnotificationservice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalNotificationService.init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // when opne auto connect to homepage not main
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EHotelFix',
      home: LoginPage(),
    );
  }
}
