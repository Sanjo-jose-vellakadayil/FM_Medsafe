import 'package:flutter/material.dart';
import 'package:fm_mobile_app/customeWidgets/login_text_field.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';
import 'package:fm_mobile_app/login/sign_in.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController mailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleSignUp() async {
    final name = nameController.text.trim();
    final email = mailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage("Please fill in all fields", Colors.orange);
      return;
    }

    // Email Validation (Standard regex)
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      _showMessage("Please enter a valid email address", Colors.orange);
      return;
    }

    // Name Validation (Alphabets and space only)
    final nameRegex = RegExp(r'^[a-zA-Z ]+$');
    if (!nameRegex.hasMatch(name)) {
      _showMessage(
        "Name should contain only alphabets and spaces",
        Colors.orange,
      );
      return;
    }

    // Password Validation (8 chars, 1 upper, 1 special, 1 number)
    // (?=.*[A-Z])       At least one uppercase
    // (?=.*[0-9])       At least one digit
    // (?=.*[!@#\$&*~])  At least one special character (basic set)
    // .{8,}             Min 8 characters
    final passwordRegex = RegExp(
      r'^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#\$&*~]).{8,}$',
    );
    if (!passwordRegex.hasMatch(password)) {
      _showMessage(
        "Password must be 8+ chars with 1 Uppercase, 1 Number, 1 Special Char",
        Colors.orange,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await registerUser(name, email, password);
      if (!mounted) return;

      if (result == 'Success') {
        _showMessage("Registration Successful! Please Sign In.", Colors.green);
        Future.delayed(Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => SignIn()),
            );
          }
        });
      } else if (result == 'User already registered') {
        _showMessage("User already registered", Colors.orange);
      } else {
        _showMessage("Registration failed. Please try again.", Colors.red);
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage("An error occurred: $e", Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(10),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 61, left: 89, right: 89),
                child: Image.asset(
                  'assets/images/sign_Up_image.png',
                  width: MediaQuery.of(context).size.width,
                  height: 224,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 72, left: 18, right: 18),
                child: LoginTextField(
                  label: 'Enter Email address',
                  icon: Icons.mail_outline,
                  controller: mailController,
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 18),
                child: LoginTextField(
                  label: 'Enter your Name',
                  icon: Icons.person,
                  controller: nameController,
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 18),
                child: LoginTextField(
                  label: 'Enter password',
                  icon: Icons.lock_outline,
                  controller: passwordController,
                  obscureText: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 18, top: 72),
                child: SizedBox(
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFFFAB24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    child: Center(
                      child:
                          _isLoading
                              ? CircularProgressIndicator(color: Colors.black)
                              : Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 68, bottom: 50),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account?",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 18,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SignIn()),
                        );
                      },
                      child: Text(
                        "Sign In",
                        style: TextStyle(
                          color: Color(0xFF1183E7),
                          fontSize: 18,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
