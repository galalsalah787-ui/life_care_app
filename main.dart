import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. استدعاء مكتبة الفايربيز
import 'screen_1.dart'; // صفحتك زي ما هي

void main() async {
  // 2. لازم نضيف كلمة async هنا
  // 3. السطرين دول هما "المفتاح" اللي بيشغل الفايربيز ويحل المشكلة
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Life Care',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Arial', // خطك المفضل زي ما هو
      ),
      home: const Screen1(), // بدايتك من الشاشة رقم 1
    );
  }
}
