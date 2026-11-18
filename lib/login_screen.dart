import 'package:flutter/material.dart';
import 'package:csit2023/register.dart';
import 'package:csit2023/mainmenu.dart';


import 'dart:convert';

import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool obscurePassword = true;
  bool isLoading = false;
  // URL ของ Login API
  final String loginApiUrl = 'http://localhost/csit2023/login.php';
  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ฟังก์ชันกลางสําหรับแสดง Popup Modal
  Future<void> _showMessageDialog({
    required String title,
    required String message,
    required IconData icon,
    required Color iconColor,
    String buttonText = 'ตกลง',
    VoidCallback? onConfirm,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 70),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),

          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (onConfirm != null) {
                  onConfirm();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF673AB7),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 10,
                ),
              ),
              child: Text(buttonText),
            ),
          ],
        );
      },
    );
  }

  // ส่ง Email และ Password ไปตรวจสอบกับ login.php
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http.post(
        Uri.parse(loginApiUrl),
        headers: {'Accept': 'application/json'},

        body: {
          'email': usernameController.text.trim(),
          'password': passwordController.text,
        },
      );
      debugPrint('Login HTTP Status: ${response.statusCode}');
      debugPrint('Login Response: ${response.body}');
      if (response.statusCode != 200) {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
      final contentType = response.headers['content-type'] ?? '';
      if (!contentType.contains('application/json')) {
        throw Exception('PHP ไม่ได้ส่ง JSON กลับมา');
      }
      final result = jsonDecode(response.body);
      if (!mounted) return;
      if (result['status'] == 'success') {
        final displayName = result['firstname'] ?? result['email'] ?? '';
        await _showMessageDialog(
          title: 'ยินดีต้อนรับ',
          message: displayName.toString().isNotEmpty
              ? 'ยินดีต้อนรับ $displayName เข้าสู่ CSIT Family'
              : 'เข้าสู่ระบบสําเร็จ',
          icon: Icons.check_circle,
          iconColor: Colors.green,
          onConfirm: () {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainMenu()),
            );
          },
        );
      } else if (result['status'] == 'not_found') {
        await _showMessageDialog(
          title: 'เข้าสู่ระบบไม่สําเร็จ',
          message: 'ไม่พบข้อมูล กรุณาตรวจสอบ Email และ Password',
          icon: Icons.error_outline,
          iconColor: Colors.red,
        );
      } else {
        await _showMessageDialog(
          title: 'เกิดข้อผิดพลาด',
          message: result['message'] ?? 'ไม่สามารถเข้าสู่ระบบได้',
          icon: Icons.warning_amber_rounded,
          iconColor: Colors.orange,
        );
      }
    } catch (e) {
      if (!mounted) return;
      await _showMessageDialog(
        title: 'เชื่อมต่อไม่สําเร็จ',
        message: 'เกิดข้อผิดพลาดในการติดต่อ Server: $e',
        icon: Icons.error_outline,
        iconColor: Colors.red,
      );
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
      backgroundColor: const Color(0xFFF8F6FC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;

            final contentWidth = screenWidth > 500 ? 420.0 : screenWidth * 0.88;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: 30,
                  horizontal: 20,
                ),
                child: SizedBox(
                  width: contentWidth,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // CSIT Logo
                        Image.asset(
                          'images/csitlogo.png',
                          width: screenWidth < 400 ? 150 : 190,
                          height: 190,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 15),
                        // Application Name
                        const Text(
                          'Welcome to CSIT Family',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF51258A),
                          ),
                        ),

                        const SizedBox(height: 8),
                        const Text(
                          'Sign in to your account',
                          style: TextStyle(fontSize: 15, color: Colors.grey),
                        ),
                        const SizedBox(height: 35),
                        // Username
                        TextFormField(
                          controller: usernameController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            hintText: 'Enter your email address',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter username';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // Password
                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,

                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter password';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        // Forgot Password
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              // TODO: Navigate to Forgot Password
                            },
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: Color(0xFF673AB7),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF673AB7),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,

                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Text(
                                    'LOGIN',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Register
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Don't have an account? ",
                              style: TextStyle(color: Colors.black54),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Register',

                                style: TextStyle(
                                  color: Color(0xFF673AB7),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'CSIT - Computer Science & Information Technology',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: Colors.grey),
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
