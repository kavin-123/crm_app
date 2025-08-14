// import 'package:crm_app/pages/homepage.dart';
// import 'package:crm_app/pages/loginpage.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// // Authentication State Model
// class AuthState {
//   final bool isLoggedIn;
//   final String? userId;
//   final String? email;
//   final String? name;
//   final String? profileImageUrl;

//   AuthState({
//     required this.isLoggedIn,
//     this.userId,
//     this.email,
//     this.name,
//     this.profileImageUrl,
//   });

//   AuthState copyWith({
//     bool? isLoggedIn,
//     String? userId,
//     String? email,
//     String? name,
//     String? profileImageUrl,
//   }) {
//     return AuthState(
//       isLoggedIn: isLoggedIn ?? this.isLoggedIn,
//       userId: userId ?? this.userId,
//       email: email ?? this.email,
//       name: name ?? this.name,
//       profileImageUrl: profileImageUrl ?? this.profileImageUrl,
//     );
//   }
// }

// // Riverpod StateNotifier
// class AuthNotifier extends StateNotifier<AuthState> {
//   AuthNotifier() : super(AuthState(isLoggedIn: false));

//   void login({
//     required String userId,
//     required String email,
//     required String name,
//     required String profileImageUrl,
//   }) {
//     state = AuthState(
//       isLoggedIn: true,
//       userId: userId,
//       email: email,
//       name: name,
//       profileImageUrl: profileImageUrl,
//     );
//   }

//   void logout() {
//     state = AuthState(isLoggedIn: false);
//   }
// }
// final authStateNavigatuion = StreamProvider<User?>((ref) {
//   return FirebaseAuth.instance.authStateChanges();
// });
// // Provider
// final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
//   (ref) => AuthNotifier(),
// );
// class AuthWrapper extends ConsumerWidget {
//   const AuthWrapper({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final authState = ref.watch(authProvider);

//     if (!authState.isLoggedIn) {
//       return const LoginPage(); // Your login page
//     } else {
//       final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
//   return FirebaseAuth.instance;
// });

// // A provider that listens to Firebase auth changes
// final authStateChangesProvider = StreamProvider<User?>((ref) {
//   final firebaseAuth = ref.watch(firebaseAuthProvider);
//   return firebaseAuth.authStateChanges();
// });
//       return const Homepage();
//     }
//   }
// }

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Auth instance provider
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Stream provider to listen to Firebase Auth changes
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Helper provider to get the current user directly
final currentUserProvider = Provider<User?>((ref) {
  return FirebaseAuth.instance.currentUser;
});

/// Listens to Firebase auth state changes
final authStateChangesProvider = StreamProvider<User?>((ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  return firebaseAuth.authStateChanges();
});
