import 'package:flutter/material.dart';
import 'login_screen.dart'; // 3.1 Import หน้า Login

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            final logoWidth = (screenWidth * 0.65).clamp(150.0, 350.0);
            final logoHeight = (screenHeight * 0.40).clamp(150.0, 350.0);
            final buttonWidth = (screenWidth * 0.80).clamp(200.0, 300.0);

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'images/csitlogo.png',
                          width: logoWidth,
                          height: logoHeight,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Welcome!! CSIT Family',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: screenWidth < 400 ? 22 : 30,
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: buttonWidth,
                          height: 50,
                          child: OutlinedButton(
                            // 3.2 เพิ่ม Navigator.push เปิดหน้า LoginScreen
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color.fromARGB(255, 164, 128, 225),
                                width: 2,
                              ),
                              backgroundColor: const Color.fromARGB(
                                255,
                                164,
                                128,
                                225,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'เริ่มใช้งาน',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}