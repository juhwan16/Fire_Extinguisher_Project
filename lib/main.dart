// lib/main.dart

import 'package:flutter/material.dart';
import 'package:server_extinguisher_app/lib/login_screen.dart'; // ✅ 로그인 화면 import
// import 'package:smart_extinguisher_app/screens/register.dart'; // 🚨 main.dart에서 직접 사용하지 않으므로 제거

void main() {
  // 🚨 서버 통신을 사용하지 않으므로 ensureInitialized() 제거
  runApp(const MyApp());
}

// ✅ StatelessWidget으로 복원 (자동 로그인 없음)
class MyApp extends StatelessWidget { 
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '소화기 관리 앱',
      theme: ThemeData(
        // 앱 테마 설정
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      
      // ✅ 앱의 시작 화면을 LoginScreen으로 고정
      home: const LoginScreen(), 
      
      debugShowCheckedModeBanner: false,
    );
  }
}