// lib/screens/list.dart (서버 연동 버전)

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io'; // Image.file을 위해 임시로 유지 (Image.network 오류 시 대비)

import 'package:smart_extinguisher_app/screens/detail.dart';
import 'package:smart_extinguisher_app/models/fire_extinguisher.dart';
import 'package:smart_extinguisher_app/login_screen.dart'; 
import 'package:smart_extinguisher_app/utils/http_helper.dart' as http_helper; // ✅ 별칭(prefix) 부여

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  bool _isLoading = true;
  List<FireExtinguisher> _extinguishers = []; // 로컬 상태 변수 사용

  @override
  void initState() {
    super.initState();
    _loadExtinguishersFromServer(); // 서버에서 로드
  }

  // 서버에서 데이터 로드 함수
  Future<void> _loadExtinguishersFromServer() async {
    if (!mounted) return;
    setState(() { _isLoading = true; });
    try {
      final response = await http_helper.httpGet('/extinguishers', context: context);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        setState(() {
          _extinguishers = jsonList
              .map((json) => FireExtinguisher.fromJson(json as Map<String, dynamic>))
              .toList();
        });
      } else if (response.statusCode != 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('목록 로드 실패: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print("목록 API 오류: $e");
       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('네트워크 오류 또는 서버 응답 오류')),
      );
    } finally {
       if (mounted) {
         setState(() { _isLoading = false; }); // 로딩 종료
       }
    }
  }

  // 상세 화면 이동 함수
  void _navigateToDetail(FireExtinguisher extinguisher) async {
    if (!mounted) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(extinguisher: extinguisher),
      ),
    );
    if (result == true) { // 상세 화면에서 변경사항이 있었으면 새로고침
      _loadExtinguishersFromServer();
    }
  }

  // 삭제 함수 (서버 API 연동)
  void _deleteExtinguisher(String id) async {
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('삭제 확인'),
        content: const Text('정말로 이 소화기를 삭제하시겠습니까?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('취소')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('삭제', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        if (!mounted) return;
        setState(() { _isLoading = true; });

        final response = await http_helper.httpDelete('/extinguishers/$id', context: context);

        if (!mounted) return;

        if (response.statusCode == 200 || response.statusCode == 204) {
           ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text('✅ 소화기가 서버에서 삭제되었습니다.'), backgroundColor: Colors.green)
           );
           _loadExtinguishersFromServer(); // 목록 새로고침
        } else if (response.statusCode != 401) {
           final responseBody = jsonDecode(response.body);
           ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text('삭제 실패: ${responseBody['message'] ?? response.statusCode}'))
           );
        }
      } catch (e) {
         print("삭제 API 오류: $e");
         if (!mounted) return;
         ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('네트워크 오류 또는 서버 응답 오류'))
         );
      } finally {
          if (mounted) {
            setState(() { _isLoading = false; });
          }
      }
    }
  }

  // 로그아웃 함수
  void _logout() async {
    print("로그아웃 버튼 눌림");
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    print("토큰 삭제 완료");
    if (mounted) {
      print("LoginScreen으로 이동 시도");
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      print("화면 이동 불가 (mounted == false)");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('소화기 목록 (서버)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: '로그아웃',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadExtinguishersFromServer,
            tooltip: '목록 새로고침',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _extinguishers.isEmpty
              ? const Center(child: Text('서버에 저장된 소화기가 없습니다.'))
              : ListView.builder(
                  itemCount: _extinguishers.length,
                  itemBuilder: (context, index) {
                    final extinguisher = _extinguishers[index];

                    Widget leadingWidget;
                    if (extinguisher.imagePath != null && extinguisher.imagePath!.isNotEmpty) {
                      
                      // ✅ http_helper.imageRootUrl 사용
                      final imageUrl = '${http_helper.imageRootUrl}${extinguisher.imagePath!}'; 
                      
                      leadingWidget = ClipRRect(
                        borderRadius: BorderRadius.circular(4.0),
                        child: Image.network(
                          imageUrl,
                          width: 50, height: 50, fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(width: 50, height: 50, color: Colors.grey[200]);
                          },
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 50, height: 50,
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                          ),
                        ),
                      );
                    } else {
                      leadingWidget = Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: const Icon(Icons.fire_extinguisher_outlined, size: 40, color: Colors.grey),
                      );
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: leadingWidget,
                        title: Text(extinguisher.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () => _navigateToDetail(extinguisher),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed: () => _deleteExtinguisher(extinguisher.id),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}