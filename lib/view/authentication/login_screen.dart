
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:project_demo/constants/app_images.dart';
import 'package:project_demo/repository/user_repo.dart';
import 'package:project_demo/repository/user_repo_impl.dart';
import 'package:project_demo/view/authentication/forgot_password_screen.dart';
import 'package:project_demo/view/authentication/register_screen.dart';
import 'package:project_demo/view/authentication/widgets/social_mediacard.dart';
import 'package:project_demo/view/dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  final UserRepo? userRepo;

  const LoginScreen({super.key, this.userRepo});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  UserRepo get userRepo {
    if (widget.userRepo != null) return widget.userRepo!;
    try {
      return context.read<UserRepo>();
    } catch (_) {
      return UserRepoImpl();
    }
  }

  bool visibility = true;
  bool isLoading = false;

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF172554);
  static const Color lightBlue = Color(0xFFEFF6FF);

  Future<void> saveToLocal(String uid) async {
    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setString('userId', uid);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showToast(String message, {bool isSuccess = false}) {
    try {
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        textColor: Colors.white,
        fontSize: 14,
      ).catchError((_) => null);
    } catch (_) {}
  }

  Future<void> login() async {

    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showToast("Please enter email and password");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final uid = await userRepo.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (!mounted) return;

      if (uid != null) {

        await saveToLocal(uid);

        if (!mounted) return;

        showToast(
          "Login successful!",
          isSuccess: true,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardScreen(),
          ),
        );
      } else {
        showToast("Login failed. Please try again.");
      }

    } on FirebaseAuthException catch (e) {

      String message = "Login failed";

      if (e.code == 'user-not-found') {
        message = "No user found with this email";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address";
      } else if (e.code == 'invalid-credential') {
        message = "Invalid email or password";
      } else if (e.code == 'user-disabled') {
        message = "This account has been disabled";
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

  // Reusable Input Decoration
  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryBlue,
        size: 21,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 25,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Logo / App Icon
              Center(
                child: Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.lock_person_rounded,
                    color: primaryBlue,
                    size: 38,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Heading
              const Center(
                child: Text(
                  "Welcome Back!",
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
              ),

              const SizedBox(height: 9),

              const Center(
                child: Text(
                  "Sign in to continue to your account",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // Email Label
              const Text(
                "Email Address",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: darkBlue,
                ),
              ),

              const SizedBox(height: 10),

              // Email Input
              TextFormField(
                key: const Key("loginEmail"),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: inputDecoration(
                  hint: "Enter your email",
                  icon: Icons.email_outlined,
                ),
              ),

              const SizedBox(height: 22),

              // Password Label
              const Text(
                "Password",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: darkBlue,
                ),
              ),

              const SizedBox(height: 10),

              // Password Input
              TextFormField(
                key: const Key("loginPassword"),
                controller: passwordController,
                obscureText: visibility,
                decoration: inputDecoration(
                  hint: "Enter your password",
                  icon: Icons.lock_outline_rounded,
                  suffix: IconButton(
                    key: const Key("btnToggleLoginPassword"),
                    onPressed: () {
                      setState(() {
                        visibility = !visibility;
                      });
                    },
                    icon: Icon(
                      visibility
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  key: const Key("btnGoToForgotPassword"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const ForgotPasswordScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: primaryBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Sign In Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  key: const Key("btnLogin"),
                  onPressed: isLoading ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                    height: 23,
                    width: 23,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    "Sign In",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Divider
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: Color(0xFFE2E8F0)),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Text(
                      "Or continue with",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: Color(0xFFE2E8F0)),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Social Login
              Row(
                children: [
                  Expanded(
                    child: SocialMediaCard(
                      imagePath: AppImages.facebook,
                      label: 'Facebook',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SocialMediaCard(
                      imagePath: AppImages.google,
                      label: 'Google',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 35),

              // Register Section
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    key: const Key("btnGoToRegister"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Sign Up",
                      style: TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
