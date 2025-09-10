import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:untitled/screens/signUp.dart';

import '../BackgroundPainter3.dart';
import '../providers/sign_in_provider.dart';
import '../theme/textStyles.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SignInProvider(),
      child: SignInBody(),
    );
  }
}

class SignInBody extends StatelessWidget {
  const SignInBody({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SignInProvider>(context);
    return Scaffold(
      backgroundColor: Color.fromRGBO(233, 236, 239, 1),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: BackgroundPainter3(
                  color1: pink1,
                  color2: pink2,
                  color3: pink3,
                  color4: pink4,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome Back 🩷', style: AppTextStyles.heading),
                    Text(
                      'Hey! Good to see you again',
                      style: AppTextStyles.subheading,
                    ),
                    SizedBox(height: 30,),
                    _buildTextField(
                      controller: provider.emailController,
                      hintText: "Email",
                      icon: Icons.mail,
                      errorText: provider.emailError
                    ),
                    SizedBox(height: 20),
                    _buildTextField(
                      controller: provider.passwordController,
                      hintText: "Password",
                      icon: Icons.key,
                      isPassword: true,
                      errorText: provider.passwordError,
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Checkbox(
                          value: provider.remeberMe,
                          onChanged: provider.toggleRemeberMe,
                        ),
                        Text("Remember me", style: AppTextStyles.light),
                        Spacer(),
                        TextButton(
                          onPressed: () {
                            //to be changed to navigate to forgot password screen
                            if (kDebugMode) {
                              print('Forgot password button pressed');
                            }
                          },
                          child: Text(
                            "Forgot Password?",
                            style: AppTextStyles.light,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30,),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () => provider.signIn(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(20),
                          ),
                        ),
                        child: provider.isLoading
                            ? CircularProgressIndicator(color: Colors.black)
                            : Text(
                                "Sign In",
                                style: TextStyle(color: Colors.black),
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
                            : () => provider.signInWithGoogle(context),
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
                    if(provider.error != null)
                      Text(provider.error!),
                    SizedBox(height: 20,),
                    TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => SignUpScreen(),),);
                        },
                        child: Center(child: Text("Not a memeber ? Sign Up" , style: TextStyle(color: Colors.black , fontSize: 16),)),),
                  ],
                ),
            ),

          ],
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
            padding: const EdgeInsets.only(left: 19.0, top: 4.0),
            child: Text(
              errorText,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
