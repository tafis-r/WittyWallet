import 'package:flutter/material.dart';
import 'package:wittywallet/auth/auth_service.dart';
import 'package:wittywallet/pages/expenses_page.dart';
import 'package:wittywallet/pages/history_page.dart';
import 'package:wittywallet/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _navigateTo(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List _pages = [
    ExpensesPage(),
    HistoryPage(),
    ProfilePage(),
  ];

  final authService = AuthService();

  void logout() async {
    await authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _navigateTo,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.note),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        selectedItemColor: Colors.yellow[700],
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}
