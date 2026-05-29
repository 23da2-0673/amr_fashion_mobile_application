import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';
import '../home/home_screen.dart';
import '../welcome_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() =>
      _AuthGateState();
}

class _AuthGateState
    extends State<AuthGate> {

  @override
  void initState() {
    super.initState();

    checkLogin();
  }

  Future<void> checkLogin() async {

    User? user =
        FirebaseAuth.instance.currentUser;

    // USER NOT LOGGED IN
    if (user == null) {

      if (!mounted) return;

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(
          builder: (_) =>
              const WelcomeScreen(),
        ),
      );

      return;
    }

    // USER LOGGED IN
    final provider =
        context.read<AppProvider>();

    // LOAD FIREBASE DATA
    await provider.loadCart();

    await provider.loadWishlist();

    if (!mounted) return;

    Navigator.pushReplacement(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const HomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(

      body: Center(
        child:
            CircularProgressIndicator(),
      ),
    );
  }
}