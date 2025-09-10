import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:untitled/BackgroundPainter2.dart'
    hide pink1, pink2, pink3, pink4;
import 'package:untitled/screens/signIn.dart';

import '../BackgroundPainter.dart';
import '../providers/sign_up_provider.dart';


class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
      return ChangeNotifierProvider(
          create: (context) => SignUpProvider(),
        child: Consumer<SignUpProvider>(
          builder: (BuildContext context, provider , child) =>
          Scaffold(
      backgroundColor: Color.fromRGBO(233, 236, 239, 1),
      body: SafeArea(
        child: Stack(
          children: [
            // Optimize background painting
            Positioned.fill(
              child: CustomPaint(
                painter: BackgroundPainter2(
                  color1: pink1,
                  color2: pink2,
                  color3: pink3,
                  color4: pink4,
                  color5: gray,
                  color6: white,
                ),
              ),
            ),
            // Main content
            ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              children: [
                SizedBox(height: 50), // Add top padding
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sign Up 🩷",
                        style: TextStyle(
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'OregonLDO',
                        ),
                      ),
                      SizedBox(height: 9),
                      Text(
                        "Hello! let's join with us",
                        style: TextStyle(fontSize: 24),
                      ),
                    ],
                  ),
                ),
                _buildTextField(
                  controller: provider.fullNameController,
                  hintText: "Full Name",
                  icon: Icons.person,
                  errorText: provider.fullNameError,
                ),
                SizedBox(height: 20),
                _buildTextField(
                      controller: provider.emailController,
                      hintText: "Email",
                      icon: Icons.email,
                      errorText: provider.emailError,
                    ),
                SizedBox(height: 20),
                _buildTextField(
                  controller: provider.passwordController,
                  hintText: "Password",
                  icon: Icons.lock,
                  isPassword: true,
                  errorText: provider.passwordError,
                ),
                SizedBox(height: 20),
                _buildTextField(
                      controller: provider.confirmPasswordController,
                      hintText: "Confirm Password",
                      icon: Icons.lock,
                      isPassword: true,
                      errorText: provider.confirmPasswordError,

                    ),
                if(provider.error != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, top: 4.0),
                    child: Text(
                      provider.error!,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                SizedBox(height: 60),
                provider.isLoading
                    ? Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: provider.isLoading
                                ? Colors.grey
                                : Colors.white,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: provider.isLoading ? 0 : 2,
                          ),
                          onPressed: provider.isLoading
                              ? null
                              : () {
                                  provider.signUp(context);
                                },
                          child: provider.isLoading
                              ? Center(child: CircularProgressIndicator(),)
                              : Text(
                            "Sign Up",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ),
                ),
                SizedBox(height: 20,),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: provider.isLoading
                        ? null
                        : () => provider.signUpWithGoogle(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(20),
                      ),
                    ),
                    child: provider.isLoading
                        ? CircularProgressIndicator(color: Colors.black)
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(FontAwesomeIcons.google, color: Colors.black,),
                        SizedBox(width: 10,),
                        Text(
                          "Sign In with Google",
                          style: TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => SignInScreen(),),);
                  },
                  child: Center(child: Text("Already a memeber ? Sign In" , style: TextStyle(color: Colors.black , fontSize: 16),),),),
              ],
            ),
          ],
        ),
      ),
    ),
          ),
      );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    String? errorText,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: isPassword,
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.transparent,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.black87,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: Colors.red),
            ),
            prefixIcon: Icon(icon, color: Colors.grey),
            hintText: hintText,
            hintStyle: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.9),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, top: 4.0),
            child: Text(
              errorText,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
