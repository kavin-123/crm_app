import 'package:crm_app/pages/chatlistscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'contactscreen.dart';
import 'profilescreen.dart';
import 'package:crm_app/provider/authstateprovider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Homepage extends ConsumerStatefulWidget {
  const Homepage({super.key});

  @override
  ConsumerState<Homepage> createState() => _HomepageState();
}

class _HomepageState extends ConsumerState<Homepage> {
  int _index = 0;
  final CurrentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authStateProvider); 

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return const Center(child: Text("No user logged in"));
        }

        final pages = [
          const ContactManagementPage(),
          UserListScreen(),
          ProfileScreen(
            name: user.displayName ?? '',
            email: user.email ?? '',
            profileImageUrl: user.photoURL ?? '',
          ),
        ];

        return Scaffold(
          body: pages[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.people), label: 'Contacts'),
              NavigationDestination(icon: Icon(Icons.chat), label: 'Chat'),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
