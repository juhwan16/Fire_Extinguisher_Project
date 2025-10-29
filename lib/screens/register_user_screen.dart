// lib/screens/register_user_screen.dart (서버 연동 버전)

import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http; // http_helper 사용
import 'dart:convert';
import 'package:smart_extinguisher_app/utils/http_helper.dart'; // ✅ HTTP 헬퍼 import

class RegisterUserScreen extends StatefulWidget {
  const RegisterUserScreen({super.key});

  @override
  State<RegisterUserScreen> createState() => _RegisterUserScreenState();
}

class _RegisterUserScreenState extends State<RegisterUserScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordObscured = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ 회원가입 처리 함수 (서버 연동)
  Future<void> _handleRegister() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('아이디와 비밀번호를 모두 입력해주세요.')),
      );
      return;
    }

    if (!mounted) return;
    setState(() { _isLoading = true; });

    var data = {
      'username': username,
      'password': password,
    };

    try {
      // ✅ httpPost 헬퍼 함수 사용
      final response = await httpPost('/register', data, context: context); 
      
      if (!mounted) return;
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) { // 201 Created (회원가입 성공)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ 회원가입 성공! 로그인 화면으로 이동합니다.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // 로그인 화면으로 돌아가기

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('회원가입 실패: ${responseBody['message'] ?? '알 수 없는 오류'}')),
        );
      }
    } catch (e) {
      print('회원가입 네트워크 오류: $e');
       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('네트워크 오류가 발생했습니다. 서버 상태를 확인해주세요.')),
      );
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; }); // 로딩 종료
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('회원가입')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: '사용자 아이디 (이메일)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_add_alt_1),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: '비밀번호',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_isPasswordObscured ? Icons.visibility_off : Icons.visibility),
                  onPressed: () {
                    setState(() {
                      _isPasswordObscured = !_isPasswordObscured;
                    });
                  },
                ),
              ),
              obscureText: _isPasswordObscured,
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _handleRegister,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('가입하기', style: TextStyle(fontSize: 18)),
                  ),
          ],
        ),
      ),
    );
  }
}