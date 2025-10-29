// lib/screens/main_navigator.dart

import 'package:flutter/material.dart';
import 'package:smart_extinguisher_app/screens/list.dart';
import 'package:smart_extinguisher_app/screens/register.dart';


class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0; 
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const RegisterScreen(), // 탭 인덱스 0
      const ListScreen(),     // 탭 인덱스 1
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.app_registration),
            label: '소화기 등록',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: '소화기 목록',
          ),
        ],
        currentIndex: _selectedIndex, 
        selectedItemColor: Colors.red, 
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped, 
      ),
    );
  }
}