import 'package:flutter/material.dart';
import 'package:fm_mobile_app/customeWidgets/login_text_field.dart';
import 'package:fm_mobile_app/login/sign_in.dart';

class EnterOtp extends StatelessWidget {
  EnterOtp({super.key});

  final TextEditingController mailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 46, left: 113, right: 113),
                child: Image.asset(
                  'assets/images/forgot_password_image.png',
                  width: 176,
                  height: 264,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 31),
                    child: Text(
                      'Forgot password',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '''Don’t worry, it happens. Please enter the address 
                  associate with your account''',
                    style: TextStyle(color: Color.fromARGB(144, 0, 0, 0)),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: 43,
                  bottom: 43,
                  right: 18,
                  left: 18,
                ),
                child: LoginTextField(
                  label: 'Enter Email address',
                  icon: Icons.mail_outline,
                  controller: mailController,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 18, right: 18),
                child: SizedBox(
                  height: 60,
                  width: MediaQuery.of(context).size.width,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFFFAB24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Get OTP',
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
                padding: const EdgeInsets.only(top: 138, bottom: 50),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Remember your password?",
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
