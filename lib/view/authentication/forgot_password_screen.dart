
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:project_demo/repository/user_repo_impl.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {

  final TextEditingController emailController =
  TextEditingController();

  final UserRepoImpl userRepo = UserRepoImpl();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  // Toast Notification
  void showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor:
      isSuccess ? Colors.green : Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  // Reset Password Function
  Future<void> resetPassword() async {

    final email = emailController.text.trim();

    // Empty Email Validation
    if (email.isEmpty) {
      showToast("Please enter your email address");
      return;
    }

    // Email Validation
    if (!RegExp(
      r'^[^@]+@[^@]+\.[^@]+$',
    ).hasMatch(email)) {
      showToast("Please enter a valid email address");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      // Send Password Reset Email
      await userRepo.forgetPassword(email);

      if (!mounted) return;

      showToast(
        "Password reset email sent successfully!",
        isSuccess: true,
      );

      emailController.clear();

    } on FirebaseAuthException catch (e) {

      String message = "Password reset failed";

      if (e.code == 'user-not-found') {
        message = "No account found with this email";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address";
      } else if (e.code == 'too-many-requests') {
        message = "Too many attempts. Try again later";
      } else if (e.code == 'network-request-failed') {
        message = "Please check your internet connection";
      }

      if (!mounted) return;

      showToast(message);

    } catch (e) {

      if (!mounted) return;

      showToast("Something went wrong. Please try again.");

    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
        ),

        child: Column(
          children: [

            // Heading
            Center(
              child: Text(
                "Forgot Password",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.blue,
                ),
              ),
            ),

            SizedBox(height: 15),

            // Description
            Center(
              child: Text(
                "Enter your email to reset your password",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
            ),

            SizedBox(height: 30),

            // Email Field
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,

              decoration: InputDecoration(
                hintText: "abc@gmail.com",

                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.transparent,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.black,
                  ),
                ),

                filled: true,
                fillColor: Colors.grey.shade200,
              ),
            ),

            SizedBox(height: 20),

            // Reset Password Button
            SizedBox(
              height: 50,
              width: double.infinity,

              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),

                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),

                onPressed:
                isLoading ? null : resetPassword,

                child: isLoading
                    ? CircularProgressIndicator(
                  color: Colors.white,
                )
                    : Text("Reset Password"),
              ),
            ),

            SizedBox(height: 15),

            // Sign In Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Text("Remember your password? "),

                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },

                  child: Text(
                    "Sign In",
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              ],
            ),

          ],
        ),
      ),
    );
  }
}
