import 'package:flutter/material.dart';

class Wholesizedbutton extends StatelessWidget {
  final String text;
  final Function()? onTap;
  const Wholesizedbutton({super.key, required this.onTap, required this.text});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15),
        margin: EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Color(0xFFffbd59),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Center(child: Text(text)),
      ),
    );
  }
}
