import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'screens/expenses_screen.dart';
import 'screens/login_screen.dart';

/// Escucha el estado de sesión en tiempo real y muestra la pantalla adecuada.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        // La key fuerza a reconstruir la pantalla si cambia el usuario.
        return ExpensesScreen(key: ValueKey(user.uid), user: user);
      },
    );
  }
}
