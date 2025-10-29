// lib/screens/register.dart (서버 이미지 업로드 버전)

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
// import 'package:uuid/uuid.dart'; // 🚨 서버에서 ID 생성
import 'package:http/http.dart' as http; 
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // 토큰 가져오기

import 'package:smart_extinguisher_app/models/fire_extinguisher.dart';
import 'package:smart_extinguisher_app/utils/http_helper.dart'; // ✅ baseUrl 사용

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 1000);
    if (pickedFile != null) {
      if (!mounted) return;
      setState(() { _selectedImage = File(pickedFile.path); });
    }
  }

  // 🚨 소화기 등록 처리 (서버 Multipart 요청)
  Future<void> _submitRegistration() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('소화기 이름을 입력해주세요.')),
      );
      return;
    }
    if (!mounted) return;
    setState(() { _isLoading = true; });

    // 1. 서버 URL 및 토큰 가져오기
    var url = Uri.parse('$baseUrl/extinguishers'); // ✅ http_helper의 baseUrl 사용
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    // 2. Multipart 요청 생성
    var request = http.MultipartRequest('POST', url);

    // 3. 헤더 추가 (JWT 인증)
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // 4. 텍스트 필드 추가
    request.fields['name'] = name;

    // 5. 이미지 파일 추가 (선택 사항)
    if (_selectedImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image', // 서버의 upload.single('image') 키와 일치
          _selectedImage!.path,
        ),
      );
      print("이미지 파일 첨부: ${_selectedImage!.path}");
    } else {
      print("이미지 파일 없음 (null)");
    }

    try {
      // 6. 요청 전송 및 응답 수신
      print("서버로 Multipart 요청 전송...");
      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);
      
      print("서버 응답 수신: ${response.statusCode}");
      print("서버 응답 본문: ${response.body}");

      if (!mounted) return;
      
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) { // 등록 성공
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${responseBody['name']}" 서버 등록 완료!')),
        );
        _nameController.clear();
        setState(() { _selectedImage = null; });

      } else if (response.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('인증 오류: ${responseBody['message'] ?? '토큰 문제'}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('등록 실패: ${responseBody['message'] ?? '서버 오류'}')),
        );
      }
    } catch (e) {
      print("❌ 등록 API 오류 (Multipart): $e");
       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('네트워크 오류 또는 서버 응답 오류')),
      );
    } finally {
       if (mounted) {
         setState(() { _isLoading = false; });
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('소화기 등록 (서버)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GestureDetector(
              onTap: () => _pickImage(ImageSource.gallery),
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200], borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: Image.file(_selectedImage!, width: 120, height: 120, fit: BoxFit.cover),
                      )
                    : const Icon(Icons.add_a_photo_outlined, size: 50, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 30),
            
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: '소화기 이름', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            
            _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submitRegistration, // ✅ 서버 업로드 함수 연결
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    minimumSize: const Size(double.infinity, 50),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('서버에 등록하기', style: TextStyle(fontSize: 18)),
                ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}