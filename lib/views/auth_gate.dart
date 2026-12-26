import 'package:flutter/material.dart';

import '../controllers/pricing_controller.dart';
import '../services/auth_service.dart';
import 'home_page.dart';
import 'login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> _futureLogged;

  @override
  void initState() {
    super.initState();
    _futureLogged = AuthService.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _futureLogged,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final logged = snapshot.data == true;

        return logged
            ? HomePage(controller: PricingController())
            : const LoginPage();
      },
    );
  }
}