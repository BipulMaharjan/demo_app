
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:project_demo/view/authentication/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.65,
        1.0,
        curve: Curves.easeIn,
      ),
    );

    // Start animation and navigate when it finishes
    _controller.forward().then((_) {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // ROCKET ANIMATION
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {

                // Rocket starts flying after 35% of animation
                final progress = Curves.easeInCubic.transform(
                  ((_controller.value - 0.35) / 0.65)
                      .clamp(0.0, 1.0),
                );

                return Transform.translate(
                  offset: Offset(
                    screenSize.width * 0.75 * progress,
                    -screenSize.height * 0.85 * progress,
                  ),
                  child: Transform.rotate(
                    angle: -0.7 * progress,
                    child: Opacity(
                      opacity: 1 - _fadeAnimation.value,
                      child: child,
                    ),
                  ),
                );
              },

              // BLUE ROCKET LOGO
              child: Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Color(0xFF2563EB),
                  size: 38,
                ),
              ),
            ),

            const SizedBox(height: 35),

            // LOADING ANIMATION (STAYS FIXED)
            const SpinKitWanderingCubes(
              color: Color(0xFF2563EB),
              size: 30,
            ),
          ],
        ),
      ),
    );
  }
}
