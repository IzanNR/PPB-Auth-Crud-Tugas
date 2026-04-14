import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:auth_crud_tugas/homepage.dart';
import 'package:auth_crud_tugas/labelspage.dart';
import 'package:auth_crud_tugas/screens/login.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          // User is logged in, show the app with bottom nav
          return const _HomeWithNav();
        } else {
          // User is not logged in, redirect to LoginScreen
          return const LoginScreen();
        }
      },
    );
  }
}

class _HomeWithNav extends StatefulWidget {
  const _HomeWithNav();

  @override
  State<_HomeWithNav> createState() => _HomeWithNavState();
}

class _HomeWithNavState extends State<_HomeWithNav> {
  int _currentIndex = 0;

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, 'login');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? "Notes" : "Labels"),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(child: Text(user.email ?? '', style: const TextStyle(fontSize: 12))),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: _currentIndex == 0 ? const HomePage() : const LabelsPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.notes), label: 'Notes'),
          BottomNavigationBarItem(icon: Icon(Icons.label), label: 'Labels'),
        ],
      ),
    );
  }
}