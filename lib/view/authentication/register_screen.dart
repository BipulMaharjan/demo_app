
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';

import 'package:project_demo/constants/app_images.dart';
import 'package:project_demo/model/user_model.dart';
import 'package:project_demo/repository/user_repo.dart';
import 'package:project_demo/repository/user_repo_impl.dart';
import 'package:project_demo/view/authentication/widgets/social_mediacard.dart';

class RegisterScreen extends StatefulWidget {
  final UserRepo? userRepo;

  const RegisterScreen({super.key, this.userRepo});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  final TextEditingController confirmPasswordController =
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
  bool confirmVisibility = true;
  bool isLoading = false;

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color darkBlue = Color(0xFF172554);
  static const Color lightBlue = Color(0xFFEFF6FF);

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Toast Notification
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

  // Register Function
  Future<void> register() async {

    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {

      showToast("Please fill in all fields");
      return;
    }

    if (!RegExp(
      r'^[^@]+@[^@]+\.[^@]+$',
    ).hasMatch(emailController.text.trim())) {

      showToast("Please enter a valid email address");
      return;
    }

    if (passwordController.text.length < 6) {

      showToast("Password must be at least 6 characters");
      return;
    }

    if (passwordController.text !=
        confirmPasswordController.text) {

      showToast("Passwords do not match");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      // Firebase Registration
      final uid = await userRepo.register(
        emailController.text.trim(),
        passwordController.text,
      );

      if (uid == null) {
        throw Exception("Account creation failed");
      }

      // Create User Model
      final user = UserModel(
        id: uid,
        name: nameController.text.trim(),
        address: "",
        contact: "",
        email: emailController.text.trim(),
      );

      // Save User Details in Firestore
      await userRepo.addUser(uid, user);

      if (!mounted) return;

      showToast(
        "Registration successful!",
        isSuccess: true,
      );

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {

      String message = "Registration failed";

      if (e.code == 'email-already-in-use') {
        message = "Email is already registered";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address";
      } else if (e.code == 'weak-password') {
        message = "Password is too weak";
      } else if (e.code == 'operation-not-allowed') {
        message = "Email registration is not enabled";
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

  // Reusable Field Label
  Widget fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: darkBlue,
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
            vertical: 20,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Back Button
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: primaryBlue,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // App Icon
              Center(
                child: Container(
                  height: 70,
                  width: 70,
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: primaryBlue,
                    size: 36,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Heading
              const Center(
                child: Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: darkBlue,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Center(
                child: Text(
                  "Sign up to get started with us",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Full Name
              fieldLabel("Full Name"),

              const SizedBox(height: 9),

              TextFormField(
                key: const Key("registerName"),
                controller: nameController,
                keyboardType: TextInputType.name,
                decoration: inputDecoration(
                  hint: "Enter your full name",
                  icon: Icons.person_outline,
                ),
              ),

              const SizedBox(height: 18),

              // Email
              fieldLabel("Email Address"),

              const SizedBox(height: 9),

              TextFormField(
                key: const Key("registerEmail"),
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: inputDecoration(
                  hint: "Enter your email",
                  icon: Icons.email_outlined,
                ),
              ),

              const SizedBox(height: 18),

              // Password
              fieldLabel("Password"),

              const SizedBox(height: 9),

              TextFormField(
                key: const Key("registerPassword"),
                controller: passwordController,
                obscureText: visibility,
                decoration: inputDecoration(
                  hint: "Create a password",
                  icon: Icons.lock_outline,
                  suffix: IconButton(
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

              const SizedBox(height: 18),

              // Confirm Password
              fieldLabel("Confirm Password"),

              const SizedBox(height: 9),

              TextFormField(
                key: const Key("registerConfirmPassword"),
                controller: confirmPasswordController,
                obscureText: confirmVisibility,
                decoration: inputDecoration(
                  hint: "Confirm your password",
                  icon: Icons.lock_outline,
                  suffix: IconButton(
                    onPressed: () {
                      setState(() {
                        confirmVisibility =
                        !confirmVisibility;
                      });
                    },
                    icon: Icon(
                      confirmVisibility
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Sign Up Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  key: const Key("btnRegister"),
                  onPressed: isLoading ? null : register,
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
                    "Create Account",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // Divider
              Row(
                children: [
                  const Expanded(
                    child: Divider(
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 15,
                    ),
                    child: Text(
                      "Or sign up with",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Social Media Cards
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

              const SizedBox(height: 30),

              // Login Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Sign In",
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
