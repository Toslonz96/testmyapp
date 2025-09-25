import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // ✅ อันนี้จะได้หลังจาก run flutterfire configure
import 'package:my_app/screen/onboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ✅ initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    DevicePreview(
      enabled: true, // Set to false to disable Device Preview
      builder: (context) => const MyApp(), // Wrap your app
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter demo app.',
      useInheritedMediaQuery: true, // ✅ เพื่อให้ DevicePreview ทำงานถูก
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      home: const OnboardingScreen(),
    );
  }
}
