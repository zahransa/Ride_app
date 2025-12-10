import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_gate.dart';
import 'driver_home_screen.dart';
import 'rider_home_screen.dart';
import 'role_selection_screen.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final currentUserDocProvider =
    StreamProvider<DocumentSnapshot<Map<String, dynamic>>?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  final user = auth.currentUser;
  if (user == null) return const Stream.empty();

  final firestore = ref.watch(firestoreProvider);
  return firestore.collection('users').doc(user.uid).snapshots();
});

class HomeRouter extends ConsumerWidget {
  const HomeRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDocAsync = ref.watch(currentUserDocProvider);

    return userDocAsync.when(
      data: (doc) {
        if (doc == null || !doc.exists) {
          return const RoleSelectionScreen();
        }

        final data = doc.data()!;
        final role = data['role'] as String?;

        if (role == 'rider') {
          return const RiderHomeScreen();
        } else if (role == 'driver') {
          return const DriverHomeScreen();
        } else {
          return const RoleSelectionScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error loading profile: $e')),
      ),
    );
  }
}
