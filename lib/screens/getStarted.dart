import 'package:flutter/material.dart';
import 'package:untitled/screens/signIn.dart';
import 'package:untitled/screens/signUp.dart';

import '../BackgroundPainter.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: BackgroundPainter(color1: pink1, color2: pink2, color3: pink3 , color4: pink4),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 15.0 , right: 85.0 , bottom: 60),
                  child: Column(
                      children: [
                        Text(
                          'Get Started',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                            fontSize: 50,
                          ),
                        ),
                        Text(
                          'Start with sign up or sign in',
                          style: TextStyle(color: Colors.black87, fontSize: 20),
                        ),
                      ],
                    ),

                ),
                SizedBox(height: 250),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white ,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(20),
                      ),
                      ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SignUpScreen()),
                    ),
                    child: const Text("SIGN UP", style: TextStyle(color: Colors.black , fontSize: 25 , fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(height: 20,),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white ,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(20),
                      ),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SignInScreen()),
                    ),
                    child: const Text("SIGN IN", style: TextStyle(color: Colors.black , fontSize: 25 , fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
