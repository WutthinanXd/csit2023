import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // User Status
  String? userStatus = 'นักศึกษา';

  // Password Visibility
  bool obscurePassword = true;

  // API Endpoint ( XAMPP )
  final String registerApiUrl = 'http://localhost/csit2023/register.php';

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // 1. ฟังก์ชันแสดงข้อความแจ้งเตือนแบบ Popup Modal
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
              ),
              child: Text(buttonText),
            ),
          ],
        );
      },
    );
  }

  // 2. ฟังก์ชันส่งข้อมูลไปยัง register.php (แก้ไขส่วนการรับค่า JSON ให้ปลอดภัย)
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(registerApiUrl),
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'first_name': firstNameController.text.trim(),
          'last_name': lastNameController.text.trim(),
          'user_status': userStatus ?? '',
          'email': emailController.text.trim(),
          'password': passwordController.text,
        },
      );

      // พิมพ์ Output ของ PHP ออกมาดูที่ Debug Console เสมอเพื่อตรวจสอบ Error
      debugPrint('HTTP Status Code: ${response.statusCode}');
      debugPrint('PHP Response Body: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result['status'] == 'success') {
          // สมัครสมาชิกสำเร็จ
          await _showMessageDialog(
            title: 'สมัครสมาชิกสำเร็จ',
            message: result['message'] ?? 'บันทึกข้อมูลสมาชิกเรียบร้อยแล้ว',
            icon: Icons.check_circle,
            iconColor: Colors.green,
            onConfirm: () {
              if (mounted) {
                Navigator.of(context).pop(); // กลับไปหน้า Login
              }
            },
          );
        } else {
          // สมัครสมาชิกไม่สำเร็จจาก Logic ของ PHP (เช่น อีเมลซ้ำ)
          await _showMessageDialog(
            title: 'สมัครสมาชิกไม่สำเร็จ',
            message: result['message'] ?? 'ไม่สามารถสมัครสมาชิกได้',
            icon: Icons.error_outline,
            iconColor: Colors.red,
          );
        }
      } else {
        // กรณีที่ PHP คืนค่า Status ไม่ใช่ 200 OK (เช่น 404, 500 หรือข้อผิดพลาดทางโค้ด PHP)
        await _showMessageDialog(
          title: 'เซิร์ฟเวอร์ตอบกลับผิดปกติ',
          message: ' Server Return Code (${response.statusCode})\n\n${response.body}',
          icon: Icons.warning_amber_rounded,
          iconColor: Colors.orange,
        );
      }
    } catch (e) {
      if (!mounted) return;
      await _showMessageDialog(
        title: 'เกิดข้อผิดพลาด',
        message: 'ไม่สามารถประมวลผลข้อมูลได้: $e',
        icon: Icons.warning_amber_rounded,
        iconColor: Colors.orange,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('ลงทะเบียนผู้ใช้'),
        backgroundColor: const Color(0xFF673AB7),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final contentWidth = screenWidth > 500 ? 420.0 : screenWidth * 0.88;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 20,
                ),
                child: SizedBox(
                  width: contentWidth,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // CSIT Logo
                        Center(
                          child: Image.asset(
                            'images/csitlogo.png',
                            width: 130,
                            height: 130,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Application Name
                        const Center(
                          child: Text(
                            'ข้อมูลผู้ใช้',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF51258A),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Center(
                          child: Text(
                            'สร้างผู้ใช้ใน CSIT Family',
                            style: TextStyle(fontSize: 15, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // First Name
                        TextFormField(
                          controller: firstNameController,
                          decoration: InputDecoration(
                            labelText: 'ชื่อ (First Name)',
                            hintText: 'กรอกชื่อ',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'กรุณากรอกชื่อ';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Last Name
                        TextFormField(
                          controller: lastNameController,
                          decoration: InputDecoration(
                            labelText: 'นามสกุล (Last Name)',
                            hintText: 'กรอกนามสกุล',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'กรุณากรอกนามสกุล';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // User Status
                        const Text(
                          'สถานะ (User Type)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text(
                                    'นักศึกษา',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  value: 'นักศึกษา',
                                  groupValue: userStatus,
                                  onChanged: (value) {
                                    setState(() {
                                      userStatus = value;
                                    });
                                  },
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<String>(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text(
                                    'อาจารย์',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  value: 'อาจารย์',
                                  groupValue: userStatus,
                                  onChanged: (value) {
                                    setState(() {
                                      userStatus = value;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Email
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            hintText: 'ระบุ Email address',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'กรุณากรอก Email';
                            }
                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return 'รูปแบบ Email ไม่ถูกต้อง';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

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
                              return 'กรุณากรอก Password';
                            }
                            if (value.length < 8) {
                              return 'Password ต้องมีอย่างน้อย 8 ตัวอักษร';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 30),

                        // Register Button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () async {
                              await _register();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF673AB7),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'ยืนยัน',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Back to Login
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'เคยลงทะเบียนใช้งานแล้ว? Login',
                              style: TextStyle(
                                color: Color(0xFF673AB7),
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