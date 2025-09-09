import 'package:flutter/material.dart';
import 'package:wittywallet/auth/auth_service.dart';
import 'package:wittywallet/components/squaretile.dart';
import 'package:wittywallet/components/textfields.dart';
import 'package:wittywallet/components/wholesizedbutton.dart';
import 'package:wittywallet/pages/login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //text editing controllers
  final emailcontroller = TextEditingController();
  final passwordcontroller = TextEditingController();
  final confirmpasswordcontroller = TextEditingController();

  //sign user up
  void signUserUp() async {
    final email = emailcontroller.text;
    final password = passwordcontroller.text;
    final confirmpassword = confirmpasswordcontroller.text;
    if (password != confirmpassword) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match!")));
      return;
    }
    showDialog(
      context: context,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
    try {
      final authservice = AuthService();
      await authservice.signUpWithEmailPassword(email, password);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
        return;
      }
    }
    Navigator.pop(context);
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
                'Let\'s Create an account for you!',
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

              //confirm password
              MyTextField(
                hintText: 'Confirm Password',
                obscureText: true,
                controller: confirmpasswordcontroller,
              ),
              const SizedBox(height: 10),

              //sign in button
              Wholesizedbutton(onTap: signUserUp, text: "Sign Up"),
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
                  Text("Already have an account? "),
                  GestureDetector(
                    child: Text(
                      "Sign In!",
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginPage()),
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
