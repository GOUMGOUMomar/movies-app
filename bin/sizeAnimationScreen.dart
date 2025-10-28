import 'package:flutter/material.dart';

class SizeAnimationScreen extends StatefulWidget {
  const SizeAnimationScreen({super.key});

  @override
  State<SizeAnimationScreen> createState() => _SizeAnimationScreenState();
}

class _SizeAnimationScreenState extends State<SizeAnimationScreen> {
  bool isBig = false;
  double fontSize = 20.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GestureDetector(
          onTap: () {
            setState(() {
              isBig = !isBig;
              if(isBig) {
                fontSize = 30.0;
              }
               else {
                fontSize = 20.0;
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
            height: 100,
            width: 100,
            child: Text('Connectez-vous',style: TextStyle(fontSize: fontSize),),
          ),
        ),
      ),
    );
  }
}