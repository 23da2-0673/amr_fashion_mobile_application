import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/app_provider.dart';
import '../../services/auth_service.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  final _nameController =
      TextEditingController();

  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  bool isLoading = false;

  bool obscurePassword = true;

  final AuthService authService =
      AuthService();

  Future<void> register() async {

    setState(() {
      isLoading = true;
    });

    String? error =
        await authService.signUp(

      name:
          _nameController.text.trim(),

      email:
          _emailController.text.trim(),

      password:
          _passwordController.text.trim(),
    );

    if (!mounted) return;

    // SUCCESS
    if (error == null) {

      final provider =
          context.read<AppProvider>();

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

    // ERROR
    else {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(error),
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(

          padding:
              const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 32,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.center,

            children: [

              const SizedBox(height: 20),

              Text(
                'AMR Fashion',

                style:
                    GoogleFonts.playfairDisplay(
                  fontSize: 42,
                  fontWeight:
                      FontWeight.bold,
                  color:
                      const Color(0xFF0D0D0D),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Create Account',

                style: GoogleFonts.inter(
                  fontSize: 20,
                  color:
                      const Color(0xFF777777),
                ),
              ),

              const SizedBox(height: 40),

              Align(
                alignment:
                    Alignment.centerLeft,

                child: Text(
                  'Full Name',

                  style:
                      GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller:
                    _nameController,

                decoration: InputDecoration(
                  hintText:
                      'Enter your name',

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFF5F5F5,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Align(
                alignment:
                    Alignment.centerLeft,

                child: Text(
                  'Email Address',

                  style:
                      GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller:
                    _emailController,

                keyboardType:
                    TextInputType
                        .emailAddress,

                decoration: InputDecoration(
                  hintText:
                      'Enter your email',

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFF5F5F5,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Align(
                alignment:
                    Alignment.centerLeft,

                child: Text(
                  'Password',

                  style:
                      GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller:
                    _passwordController,

                obscureText:
                    obscurePassword,

                decoration: InputDecoration(
                  hintText:
                      'Enter your password',

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFF5F5F5,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide:
                        BorderSide.none,
                  ),

                  suffixIcon:
                      IconButton(

                    onPressed: () {

                      setState(() {
                        obscurePassword =
                            !obscurePassword;
                      });
                    },

                    icon: Icon(

                      obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  onPressed:
                      isLoading
                          ? null
                          : register,

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.black,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        30,
                      ),
                    ),
                  ),

                  child: isLoading

                      ? const CircularProgressIndicator(
                          color:
                              Colors.white,
                        )

                      : Text(
                          'Create Account',

                          style:
                              GoogleFonts.inter(
                            fontSize: 15,

                            fontWeight:
                                FontWeight.bold,

                            color:
                                Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Text(
                    'Already have an account? ',

                    style:
                        GoogleFonts.inter(
                      fontSize: 13,

                      color:
                          const Color(
                        0xFF777777,
                      ),
                    ),
                  ),

                  GestureDetector(

                    onTap: () {

                      Navigator.pop(
                        context,
                      );
                    },

                    child: Text(
                      'Login',

                      style:
                          GoogleFonts.inter(
                        fontSize: 13,

                        fontWeight:
                            FontWeight.bold,

                        color:
                            Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}