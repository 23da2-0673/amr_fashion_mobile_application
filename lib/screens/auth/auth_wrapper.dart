import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // WAITING FOR FIREBASE TO INITIALIZE
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // USER IS LOGGED IN
        if (snapshot.hasData && snapshot.data != null) {

          // LOAD USER DATA FROM FIRESTORE
          WidgetsBinding.instance
              .addPostFrameCallback((_) {
            final provider =
                context.read<AppProvider>();
            provider.loadCart();
            provider.loadWishlist();
            provider.loadAddress();
          });

          return const HomeScreen();
        }

        // USER NOT LOGGED IN
        return const LoginScreen();
      },
    );
  }
}
