import 'package:flutter/material.dart';
import 'package:fm_mobile_app/customeWidgets/login_text_field.dart';
import 'package:fm_mobile_app/dash_board.dart';
import 'package:fm_mobile_app/gsheets/storingAndUpdating.dart';
import 'package:fm_mobile_app/login/enter_otp.dart';
import 'package:fm_mobile_app/login/sign_up.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final TextEditingController mailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleSignIn() async {
    final email = mailController.text.trim();
    final password = passwordController.text.trim();

    final List<ConnectivityResult> connectivityResult =
        await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
      _showMessage("Please turn on internet connection", Colors.orange);
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      _showMessage("Please fill in all fields", Colors.orange);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = await checkLogin(email, password);
      if (user != null) {
        if (!mounted) return;
        await saveUserSession(user['name']!, user['email']!);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => DashBoard(
                  userName: user['name']!,
                  userEmail: user['email']!,
                ),
          ),
        );
      } else {
        if (!mounted) return;
        _showMessage("Login details are wrong", Colors.red);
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
                  "assets/images/sign_In_image.png",
                  width: 224,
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
                  label: 'Enter password',
                  icon: Icons.lock_outline,
                  controller: passwordController,
                  obscureText: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 34),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EnterOtp()),
                      );
                    },
                    child: Text(
                      'Forgot password?',
                      style: TextStyle(
                        color: Color(0xFF1183E7),
                        fontSize: 18,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 18, top: 57),
                child: SizedBox(
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignIn,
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
                                'Sign In',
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
                padding: const EdgeInsets.only(top: 127, bottom: 50),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Haven't any account?",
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
                          MaterialPageRoute(builder: (_) => SignUp()),
                        );
                      },
                      child: Text(
                        "Sign Up",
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
