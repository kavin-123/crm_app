import 'package:crm_app/pages/chatlistscreen.dart';
import 'package:crm_app/pages/contactscreen.dart';
import 'package:crm_app/pages/profilescreen.dart';
import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _index = 0;
  final _pages = [
    ContactManagementPage(),
    ChatPage(
      currentUserId: '',
      otherUserId: '',
    ),
    ProfileScreen(
      name: '',
      email: '',
      profileImageUrl: '',
    )
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Contacts'),
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
