import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_gate.dart';
import 'home_router.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  Future<void> _setRole(WidgetRef ref, String role) async {
    final auth = ref.read(firebaseAuthProvider);
    final user = auth.currentUser;
    if (user == null) return;

    final firestore = ref.read(firestoreProvider);

    await firestore.collection('users').doc(user.uid).set({
      'name': user.email ?? 'User',
      'email': user.email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your role')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you a rider or a driver?'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await _setRole(ref, 'rider');
              },
              child: const Text('I am a Rider'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await _setRole(ref, 'driver');
              },
              child: const Text('I am a Driver'),
            ),
          ],
        ),
      ),
    );
  }
}
