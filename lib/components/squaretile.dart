import 'package:flutter/material.dart';

class Squaretile extends StatelessWidget {
  final String imagePath;
  const Squaretile({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFF2F0E8)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[200]
        ),
      child: Image.asset(imagePath, height: 40),
      
    );
  }
}
