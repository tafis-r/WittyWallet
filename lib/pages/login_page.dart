import 'package:flutter/material.dart';
import 'package:wittywallet/auth/auth_service.dart';
import 'package:wittywallet/components/squaretile.dart';
import 'package:wittywallet/components/textfields.dart';
import 'package:wittywallet/components/wholesizedbutton.dart';
import 'package:wittywallet/pages/register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //text editing controllers
  final emailcontroller = TextEditingController();
  final passwordcontroller = TextEditingController();

  //sign user IN
  void signUser() async {
    final email = emailcontroller.text;
    final password = passwordcontroller.text;

    //loading state
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      final authService = AuthService();
      await authService.signInWithEmailPassword(email, password);
      Navigator.pop(
        context,
      ); // <-- Add this to close the loading dialog on success
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid Credentials!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //logo
              Image.asset('assets/ww_logo.png', height: 180),
              //welcome text
              Text(
                'Welcome Back, You\'ve been missed!',
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              //email textfield
              MyTextField(
                hintText: 'Email',
                obscureText: false,
                controller: emailcontroller,
              ),
              const SizedBox(height: 10),
              //password textfield
              MyTextField(
                hintText: 'Password',
                obscureText: true,
                controller: passwordcontroller,
              ),
              const SizedBox(height: 10),
              //forgot password
              Text(
                "Forgot Password?",
                style: TextStyle(color: Color(0xFF9C854A)),
              ),
              //sign in button
              Wholesizedbutton(onTap: signUser, text: "Sign In"),
              const SizedBox(height: 50),

              //continue with
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Row(
                  children: [
                    Expanded(
                      child: Divider(thickness: 0.5, color: Color(0xFF9C854A)),
                    ),
                    Text(
                      "Or continue with",
                      style: TextStyle(color: Color(0xFF9C854A)),
                    ),
                    Expanded(
                      child: Divider(thickness: 0.5, color: Color(0xFF9C854A)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Squaretile(imagePath: 'assets/apple_logo.png'),
                  const SizedBox(width: 10),
                  Squaretile(imagePath: 'assets/google_logo.png'),
                ],
              ),
              //register now
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account? "),
                  GestureDetector(
                    child: Text(
                      "Sign Up!",
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RegisterPage()),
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
