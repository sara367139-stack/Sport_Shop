import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/presentation/auth_page.dart';
import 'package:flutter_application_1/features/home/screen/scaroll.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.repository});

  final AuthRepository? repository;

  @override
  Widget build(BuildContext context) {
    final authRepository = repository ?? AuthRepository();
    return StreamBuilder<User?>(
      stream: authRepository.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('تعذر التحقق من حالة تسجيل الدخول.')),
          );
        }
        return snapshot.hasData
            ? const Scaroll()
            : AuthPage(repository: authRepository);
      },
    );
  }
}
