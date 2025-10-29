// lib/login_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http; // http_helper와 별개로 필요할 수 있음
import 'dart:convert';

import 'package:smart_extinguisher_app/screens/main_navigator.dart';
import 'package:smart_extinguisher_app/screens/register_user_screen.dart';
import 'package:smart_extinguisher_app/utils/http_helper.dart'; // ✅ 헬퍼 import

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _email = '';
  String _password = '';
  bool _isLoading = false;
  bool _isPasswordObscured = true;

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    print('✅ 토큰 저장 완료: $token');
  }

  void _navigateToMainScreen() {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigator()),
      );
  }

  Future<void> _handleLogin() async {
    if (_email.isEmpty || _password.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('아이디와 비밀번호를 모두 입력해주세요.')),
      );
      return;
    }

    setState(() { _isLoading = true; });

    var data = {
      'username': _email,
      'password': _password,
    };

    print('🚀 서버로 로그인 요청 시작: $baseUrl/login');

    try {
      // ✅ httpPost 헬퍼 사용
      final response = await httpPost('/login', data, context: context); 
      
      if (!mounted) return;
      var responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        String token = responseBody['accessToken'] as String;
        await _saveToken(token);
        _navigateToMainScreen();

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('로그인 실패: ${responseBody['message'] ?? '알 수 없는 오류'}')),
        );
      }
    } catch (e) {
      print('❌ 로그인 처리 중 오류 발생: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('오류 발생: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  void _navigateToRegister() {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterUserScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('소화기 관리 로그인'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextField(
              decoration: const InputDecoration(
                labelText: '사용자 아이디 (이메일)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                _email = value;
              },
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: '비밀번호',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordObscured ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordObscured = !_isPasswordObscured;
                    });
                  },
                ),
              ),
              obscureText: _isPasswordObscured,
              onChanged: (value) {
                _password = value;
              },
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _handleLogin,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      '로그인',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: _navigateToRegister,
              child: const Text('계정이 없으신가요? 회원가입'),
            ),
          ],
        ),
      ),
    );
  }
}