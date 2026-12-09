import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';

import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

/// หน้ารายชื่ออาจารย์
/// เปลี่ยน API_BASE_URL ให้ตรงกับเครื่อง Server ของคุณ
class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});
  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  // Flutter Web บนเครื่องเดียวกับ AppServ ใช้ localhost ได้
  // Android/iOS ให้เปลี่ยน localhost เป็น IP ของเครื่อง Windows ที่รัน AppServ
  static const String apiBaseUrl = 'http://localhost/csit2023';
  static const String apiUrl = '$apiBaseUrl/teacher_api.php';
  static const String imageBaseUrl = '$apiBaseUrl/uploads/teachers/';
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _teachers = [];
  bool _isLoading = false;
  String? _errorMessage;
  @override
  void initState() {
    super.initState();
    fetchTeachers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchTeachers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await http
          .get(Uri.parse(apiUrl), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('Server ตอบกลับ HTTP ${response.statusCode}');
      }
      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw Exception('รูปแบบข้อมูล JSON ไม่ถูกต้อง');
      }
      if (decoded['status'] != 'success') {
        throw Exception(
          decoded['message']?.toString() ?? 'อ่านข้อมูลไม่สําเร็จ',
        );
      }
      final dynamic rows = decoded['teachers'];
      if (rows is! List) {
        throw Exception('ไม่พบรายการ teachers ใน JSON');
      }
      final loaded = rows
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      for (final teacher in loaded) {
        debugPrint(
          'Teacher ${teacher['teacher_id']} | '
          'image_file=${teacher['image_file']} | '
          'image_url=${teacher['image_url']} | '
          'resolved=${_teacherImageUrl(teacher)}',
        );
      }
      if (!mounted) return;
      setState(() {
        _teachers = loaded;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredTeachers {
    final keyword = _searchController.text.trim().toLowerCase();
    if (keyword.isEmpty) return _teachers;
    return _teachers.where((teacher) {
      final id = (teacher['teacher_id'] ?? '').toString().toLowerCase();
      final name = (teacher['teacher_name'] ?? '').toString().toLowerCase();
      final surname = (teacher['teacher_surname'] ?? '')
          .toString()
          .toLowerCase();
      final department = (teacher['depart_name'] ?? '')
          .toString()
          .toLowerCase();
      return '$id $name $surname $department'.contains(keyword);
    }).toList();
  }

  String _teacherImageUrl(Map<String, dynamic> teacher) {
    // ใช้ image_url ที่ API ส่งมาก่อน หากเป็น URL แบบ relative ให้เติม apiBaseUrl
    final apiImageUrl = (teacher['image_url'] ?? '').toString().trim();
    if (apiImageUrl.isNotEmpty) {
      if (apiImageUrl.startsWith('http://') ||
          apiImageUrl.startsWith('https://')) {
        return apiImageUrl;
      }
      final relativePath = apiImageUrl.replaceFirst(RegExp(r'^/+'), '');
      return '$apiBaseUrl/$relativePath';
    }
    // หาก API ไม่ส่ง image_url ให้สร้างจาก image_file
    final fileName = (teacher['image_file'] ?? '').toString().trim();
    if (fileName.isEmpty) return '';
    return '$imageBaseUrl${Uri.encodeComponent(fileName)}';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTeachers;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'รายชื่ออาจารย์',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2EAD45), Color(0xFF08752D)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'โหลดข้อมูลใหม่',
            onPressed: _isLoading ? null : fetchTeachers,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      // ปุ่มเพิ่มข้อมูลอาจารย์
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTeacherDialog,
        backgroundColor: const Color(0xFF7B2CBF),
        foregroundColor: const Color.fromARGB(255, 222, 230, 178),
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text(
          'เพิ่มอาจารย์',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ค้นหาจากรหัส ชื่อ นามสกุล หรือรหัสสาขา',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'ล้างคําค้นหา',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text('ทั้งหมด ${_teachers.length} คน'),
                const Spacer(),
                Text('แสดง ${filtered.length} รายการ'),
              ],
            ),
          ),
          Expanded(child: _buildContent(filtered)),
        ],
      ),
    );
  }

  // ส่งข้อมูลอาจารย์และรูปภาพไปยัง teacher_api.php
  Future<Map<String, dynamic>> _insertTeacher({
    required String teacherId,
    required String teacherName,

    required String teacherSurname,
    required String departId,
    required String imageName,
    required Uint8List imageBytes,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.fields['action'] = 'insert';
    request.fields['teacher_id'] = teacherId;
    request.fields['teacher_name'] = teacherName;
    request.fields['teacher_surname'] = teacherSurname;
    request.fields['depart_id'] = departId;
    request.files.add(
      http.MultipartFile.fromBytes('image', imageBytes, filename: imageName),
    );
    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode != 200) {
      throw Exception('Server ตอบกลับ HTTP ${response.statusCode}');
    }
    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw Exception('รูปแบบข้อมูลตอบกลับจาก Server ไม่ถูกต้อง');
    }
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'บันทึกข้อมูลอาจารย์ไม่สําเร็จ',
      );
    }
    return decoded;
  }

  // แก้ไขข้อมูลอาจารย์ผ่าน teacher_api.php (แนบรูปเฉพาะเมื่อเลือกรูปใหม่)
  Future<Map<String, dynamic>> _updateTeacher({
    required String teacherId,
    required String teacherName,
    required String teacherSurname,
    required String departId,
    String? imageName,
    Uint8List? imageBytes,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.fields['action'] = 'update';
    request.fields['teacher_id'] = teacherId;
    request.fields['teacher_name'] = teacherName;
    request.fields['teacher_surname'] = teacherSurname;
    request.fields['depart_id'] = departId;
    if (imageBytes != null && imageName != null) {
      request.files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: imageName),
      );
    }
    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode != 200) {
      throw Exception('Server ตอบกลับ HTTP ${response.statusCode}');
    }
    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw Exception('รูปแบบข้อมูลตอบกลับจาก Server ไม่ถูกต้อง');
    }
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'แก้ไขข้อมูลอาจารย์ไม่สําเร็จ',
      );
    }
    return decoded;
  }

  // ดึงรายการสาขาวิชาจาก department_api.php
  Future<List<Map<String, dynamic>>> _fetchDepartments() async {
    final departmentApiUrl = '$apiBaseUrl/department_api.php';
    final response = await http
        .get(
          Uri.parse(departmentApiUrl),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('ไม่สามารถโหลดสาขาวิชาได้ (HTTP ${response.statusCode})');
    }
    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw Exception('รูปแบบข้อมูลสาขาวิชาไม่ถูกต้อง');
    }
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'โหลดข้อมูลสาขาวิชาไม่สําเร็จ',
      );
    }
    // รองรับ JSON ที่ส่งรายการใน key departments
    final dynamic rows = decoded['departments'];
    if (rows is! List) {
      throw Exception('ไม่พบรายการ departments ใน JSON');
    }

    return rows
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  // เปิดแบบฟอร์มเพิ่มอาจารย์
  // เลือกสาขาจาก department_api.php และเลือกรูปจากเครื่อง
  // บันทึกข้อมูลและอัปโหลดรูปผ่าน teacher_api.php
  Future<void> _showAddTeacherDialog() async {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final surnameController = TextEditingController();
    List<Map<String, dynamic>> departments = [];
    bool isLoadingDepartments = true;
    String? departmentError;
    String? selectedDepartmentId;
    PlatformFile? selectedImage;
    Uint8List? selectedImageBytes;
    bool isSaving = false;
    try {
      departments = await _fetchDepartments();
    } catch (e) {
      departmentError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingDepartments = false;
    }
    if (!mounted) {
      idController.dispose();
      nameController.dispose();
      surnameController.dispose();
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color.fromARGB(255, 240, 246, 247),
              title: const Row(
                children: [
                  Icon(Icons.person_add_alt_1),
                  SizedBox(width: 8),
                  Text('เพิ่มข้อมูลอาจารย์'),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: idController,
                        decoration: const InputDecoration(
                          labelText: 'รหัสอาจารย์',

                          hintText: 'เช่น 01',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อ',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: surnameController,
                        decoration: const InputDecoration(
                          labelText: 'นามสกุล',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Dropdown เลือกสาขาวิชา
                      if (isLoadingDepartments)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),

                              SizedBox(width: 12),
                              Text('กําลังโหลดสาขาวิชา...'),
                            ],
                          ),
                        )
                      else if (departmentError != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              departmentError!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () async {
                                  setDialogState(() {
                                    isLoadingDepartments = true;
                                    departmentError = null;
                                  });
                                  try {
                                    final result = await _fetchDepartments();
                                    setDialogState(() {
                                      departments = result;
                                      isLoadingDepartments = false;
                                    });
                                  } catch (e) {
                                    setDialogState(() {
                                      departmentError = e
                                          .toString()
                                          .replaceFirst('Exception: ', '');

                                      isLoadingDepartments = false;
                                    });
                                  }
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text('โหลดสาขาอีกครั้ง'),
                              ),
                            ),
                          ],
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: selectedDepartmentId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'สาขาวิชา',
                            prefixIcon: Icon(Icons.account_tree_outlined),
                            border: UnderlineInputBorder(),
                          ),
                          hint: const Text('เลือกสาขาวิชา'),
                          items: departments.map((department) {
                            final id = (department['depart_id'] ?? '')
                                .toString();
                            final name = (department['depart_name'] ?? '')
                                .toString();
                            return DropdownMenuItem<String>(
                              value: id,
                              child: Text('$name ($id)'),
                            );
                          }).toList(),
                          onChanged: departments.isEmpty
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    selectedDepartmentId = value;
                                  });
                                },
                        ),
                      const SizedBox(height: 14),
                      // ปุ่ม Browse เลือกรูปภาพจากเครื่อง
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final PlatformFile? pickedFile =
                                await FilePicker.pickFile(type: FileType.image);
                            if (pickedFile != null) {
                              final imageBytes = await pickedFile.readAsBytes();
                              setDialogState(() {
                                selectedImage = pickedFile;
                                selectedImageBytes = imageBytes;
                              });
                            }
                          },
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Browse เลือกรูปภาพ'),
                        ),
                      ),
                      if (selectedImage != null) ...[
                        const SizedBox(height: 8),
                        if (selectedImageBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              selectedImageBytes!,
                              height: 120,

                              width: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.image, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                selectedImage!.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: 'ยกเลิกรูปภาพ',
                              onPressed: () {
                                setDialogState(() {
                                  selectedImage = null;
                                  selectedImageBytes = null;
                                });
                              },
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),

                  child: const Text('ยกเลิก'),
                ),
                FilledButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final teacherId = idController.text.trim();
                          final teacherName = nameController.text.trim();
                          final teacherSurname = surnameController.text.trim();
                          if (teacherId.isEmpty ||
                              teacherName.isEmpty ||
                              teacherSurname.isEmpty ||
                              selectedDepartmentId == null) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'กรุณากรอกรหัส ชื่อ นามสกุล และเลือกสาขาวิชา',
                                ),
                              ),
                            );
                            return;
                          }
                          if (selectedImage == null ||
                              selectedImageBytes == null) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text('กรุณาเลือกรูปภาพอาจารย์'),
                              ),
                            );
                            return;
                          }
                          setDialogState(() {
                            isSaving = true;
                          });
                          try {
                            final result = await _insertTeacher(
                              teacherId: teacherId,
                              teacherName: teacherName,
                              teacherSurname: teacherSurname,
                              departId: selectedDepartmentId!,
                              imageName: selectedImage!.name,
                              imageBytes: selectedImageBytes!,
                            );
                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            await fetchTeachers();
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['message']?.toString() ??
                                      'เพิ่มข้อมูลอาจารย์สําเร็จ',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst('Exception: ', ''),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(isSaving ? 'กําลังบันทึก...' : 'บันทึก'),
                ),
              ],
            );
          },
        );
      },
    );
    idController.dispose();
    nameController.dispose();
    surnameController.dispose();
  }

  Future<void> _showEditTeacherDialog(Map<String, dynamic> teacher) async {
    final idController = TextEditingController(
      text: (teacher['teacher_id'] ?? '').toString(),
    );
    final nameController = TextEditingController(
      text: (teacher['teacher_name'] ?? '').toString(),
    );
    final surnameController = TextEditingController(
      text: (teacher['teacher_surname'] ?? '').toString(),
    );
    List<Map<String, dynamic>> departments = [];
    bool isLoadingDepartments = true;
    String? departmentError;
    final existingDepartmentId = (teacher['depart_id'] ?? '').toString();
    String? selectedDepartmentId = existingDepartmentId.isEmpty
        ? null
        : existingDepartmentId;
    PlatformFile? selectedImage;
    Uint8List? selectedImageBytes;
    final currentImageUrl = _teacherImageUrl(teacher);
    bool isSaving = false;
    try {
      departments = await _fetchDepartments();
    } catch (e) {
      departmentError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingDepartments = false;
    }
    if (!mounted) {
      idController.dispose();
      nameController.dispose();
      surnameController.dispose();
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color.fromARGB(255, 240, 246, 247),
              title: const Row(
                children: [
                  Icon(Icons.edit_note),
                  SizedBox(width: 8),
                  Text('แก้ไขข้อมูลอาจารย์'),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: idController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'รหัสอาจารย์',
                          hintText: 'เช่น 01',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'ชื่อ',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: surnameController,
                        decoration: const InputDecoration(
                          labelText: 'นามสกุล',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Dropdown เลือกสาขาวิชา
                      if (isLoadingDepartments)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('กําลังโหลดสาขาวิชา...'),
                            ],
                          ),
                        )
                      else if (departmentError != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              departmentError!,

                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () async {
                                  setDialogState(() {
                                    isLoadingDepartments = true;
                                    departmentError = null;
                                  });
                                  try {
                                    final result = await _fetchDepartments();
                                    setDialogState(() {
                                      departments = result;
                                      isLoadingDepartments = false;
                                    });
                                  } catch (e) {
                                    setDialogState(() {
                                      departmentError = e
                                          .toString()
                                          .replaceFirst('Exception: ', '');
                                      isLoadingDepartments = false;
                                    });
                                  }
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text('โหลดสาขาอีกครั้ง'),
                              ),
                            ),
                          ],
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: selectedDepartmentId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'สาขาวิชา',
                            prefixIcon: Icon(Icons.account_tree_outlined),
                            border: UnderlineInputBorder(),
                          ),
                          hint: const Text('เลือกสาขาวิชา'),
                          items: departments.map((department) {
                            final id = (department['depart_id'] ?? '')
                                .toString();
                            final name = (department['depart_name'] ?? '')
                                .toString();
                            return DropdownMenuItem<String>(
                              value: id,
                              child: Text('$name ($id)'),
                            );
                          }).toList(),
                          onChanged: departments.isEmpty
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    selectedDepartmentId = value;
                                  });
                                },
                        ),
                      const SizedBox(height: 14),
                      // แสดงรูปภาพปัจจุบัน และอนุญาตให้เลือกรูปใหม่แทน
                      if (selectedImage == null &&
                          currentImageUrl.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        TeacherCircleImage(
                          imageUrl: currentImageUrl,
                          diameter: 110,
                          fallback: const Icon(Icons.person, size: 54),
                        ),
                        const SizedBox(height: 6),
                        const Text('รูปภาพปัจจุบัน'),
                      ],
                      // ปุ่ม Browse เลือกรูปภาพใหม่ (ไม่เลือกก็ได้)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final PlatformFile? pickedFile =
                                await FilePicker.pickFile(type: FileType.image);
                            if (pickedFile != null) {
                              final imageBytes = await pickedFile.readAsBytes();
                              setDialogState(() {
                                selectedImage = pickedFile;
                                selectedImageBytes = imageBytes;
                              });
                            }
                          },
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Browse เลือกรูปภาพ'),
                        ),
                      ),
                      if (selectedImage != null) ...[
                        const SizedBox(height: 8),
                        if (selectedImageBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              selectedImageBytes!,
                              height: 120,
                              width: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.image, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                selectedImage!.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: 'ยกเลิกรูปภาพ',
                              onPressed: () {
                                setDialogState(() {
                                  selectedImage = null;
                                  selectedImageBytes = null;
                                });
                              },
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('ยกเลิก'),
                ),
                FilledButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final teacherId = idController.text.trim();
                          final teacherName = nameController.text.trim();
                          final teacherSurname = surnameController.text.trim();
                          if (teacherId.isEmpty ||
                              teacherName.isEmpty ||
                              teacherSurname.isEmpty ||
                              selectedDepartmentId == null) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'กรุณากรอกรหัส ชื่อ นามสกุล และเลือกสาขาวิชา',
                                ),
                              ),
                            );
                            return;
                          }
                          setDialogState(() {
                            isSaving = true;
                          });
                          try {
                            final result = await _updateTeacher(
                              teacherId: teacherId,
                              teacherName: teacherName,
                              teacherSurname: teacherSurname,

                              departId: selectedDepartmentId!,
                              imageName: selectedImage?.name,
                              imageBytes: selectedImageBytes,
                            );
                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            await fetchTeachers();
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['message']?.toString() ??
                                      'แก้ไขข้อมูลอาจารย์สําเร็จ',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst('Exception: ', ''),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(isSaving ? 'กําลังบันทึก...' : 'บันทึกการแก้ไข'),
                ),
              ],
            );
          },
        );
      },
    );
    idController.dispose();
    nameController.dispose();
    surnameController.dispose();
  }

  // กําหนดสถานะ void = 1 เพื่อยกเลิก/ซ่อนข้อมูลอาจารย์
  Future<Map<String, dynamic>> _voidTeacher({required String teacherId}) async {
    final request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.fields['action'] = 'void';
    request.fields['teacher_id'] = teacherId;
    request.fields['void'] = '1';
    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode != 200) {
      throw Exception('Server ตอบกลับ HTTP ${response.statusCode}');
    }
    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw Exception('รูปแบบข้อมูลตอบกลับจาก Server ไม่ถูกต้อง');
    }
    if (decoded['status'] != 'success') {
      throw Exception(
        decoded['message']?.toString() ?? 'ยกเลิกข้อมูลอาจารย์ไม่สําเร็จ',
      );
    }
    return decoded;
  }

  // แสดงรายละเอียดและยืนยันก่อนกําหนด void = 1
  Future<void> _showVoidTeacherDialog(Map<String, dynamic> teacher) async {
    final teacherId = (teacher['teacher_id'] ?? '').toString();
    final teacherName = [
      (teacher['teacher_name'] ?? '').toString(),
      (teacher['teacher_surname'] ?? '').toString(),
    ].where((part) => part.isNotEmpty).join(' ');
    bool isSubmitting = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.delete_outline, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(child: Text('ยืนยันการยกเลิกข้อมูลอาจารย์')),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildAvatar(teacher, radius: 48),
                      const SizedBox(height: 14),
                      Text(
                        teacherName.isEmpty ? 'ไม่ระบุชื่อ' : teacherName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _detailRow('รหัสอาจารย์', teacherId),
                      _detailRow('ชื่อ', teacher['teacher_name']),
                      _detailRow('นามสกุล', teacher['teacher_surname']),
                      _detailRow('รหัสสาขา', teacher['depart_id']),
                      _detailRow('ชื่อสาขา', teacher['depart_name']),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.25),
                          ),
                        ),
                        child: const Text(
                          'เมื่อยืนยัน ระบบจะส่งค่า void = 1 ไปยัง API '
                          'เพื่อเปลี่ยนสถานะข้อมูลอาจารย์ '
                          'รายการนี้จะไม่แสดงในรายการ หาก API กรองข้อมูล void = 0',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('ยกเลิก'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          setDialogState(() => isSubmitting = true);
                          try {
                            final result = await _voidTeacher(
                              teacherId: teacherId,
                            );

                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            await fetchTeachers();
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['message']?.toString() ?? 'เปลี่ยนสถานะอาจารย์เป็น void = 1 สําเร็จ',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            setDialogState(() => isSubmitting = false);
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst('Exception: ', ''),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(isSubmitting ? 'กําลังยืนยัน...' : 'ยืนยัน'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildContent(List<Map<String, dynamic>> filtered) {
    if (_isLoading && _teachers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null && _teachers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 52,
                color: Color.fromARGB(255, 251, 249, 249),
              ),
              const SizedBox(height: 12),
              const Text(
                'ไม่สามารถโหลดข้อมูลได้',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(_errorMessage!, textAlign: TextAlign.center),

              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: fetchTeachers,
                icon: const Icon(Icons.refresh),
                label: const Text('ลองอีกครั้ง'),
              ),
            ],
          ),
        ),
      );
    }
    if (_teachers.isEmpty) {
      return RefreshIndicator(
        onRefresh: fetchTeachers,
        child: ListView(
          children: const [
            SizedBox(height: 140),
            Icon(Icons.people_outline, size: 56, color: Colors.grey),
            SizedBox(height: 12),
            Center(child: Text('ยังไม่มีข้อมูลอาจารย์')),
          ],
        ),
      );
    }
    if (filtered.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 100),
          Icon(Icons.search_off, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Center(child: Text('ไม่พบข้อมูลที่ค้นหา')),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: fetchTeachers,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final teacher = filtered[index];
          final name = [
            (teacher['teacher_name'] ?? '').toString(),
            (teacher['teacher_surname'] ?? '').toString(),
          ].where((part) => part.isNotEmpty).join(' ');
          return Card(
            elevation: 1,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              leading: _buildAvatar(teacher, radius: 28),
              title: Text(
                name.isEmpty ? 'ไม่ระบุชื่อ' : name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'รหัสอาจารย์: ${teacher['teacher_id'] ?? '-'}'
                ' | สาขา: ${teacher['depart_name'] ?? '-'}'
                '${teacher['void'].toString() == '1' ? ' (ยกเลิก)' : ''}',
                style: TextStyle(
                  color: teacher['void'].toString() == '1'
                      ? Colors.red
                      : Colors.black87,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (teacher['void'].toString() != '1') ...[
                    IconButton(
                      tooltip: 'แก้ไขข้อมูลอาจารย์',
                      icon: const Icon(Icons.edit, color: Colors.deepPurple),
                      onPressed: () => _showEditTeacherDialog(teacher),
                    ),
                    IconButton(
                      tooltip: 'ยกเลิกข้อมูล',
                      icon: const Icon(Icons.delete, color: Colors.deepPurple),
                      onPressed: () => _showVoidTeacherDialog(teacher),
                    ),
                  ],
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: () => _openTeacherDetail(teacher),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(Map<String, dynamic> teacher, {double radius = 40}) {
    final url = _teacherImageUrl(teacher);
    final imageFile = (teacher['image_file'] ?? '').toString();

    if (url.isEmpty) {
      debugPrint(
        'Teacher image missing: teacher_id=${teacher['teacher_id']}, '
        'image_file=$imageFile, image_url=${teacher['image_url']}',
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.blueGrey.shade50,
      child: url.isEmpty
          ? Icon(Icons.person, size: radius, color: Colors.blueGrey)
          : TeacherCircleImage(
              imageUrl: url,
              diameter: radius * 2,
              fallback: Icon(
                Icons.person,
                size: radius,
                color: Colors.blueGrey,
              ),
            ),
    );
  }

  void _openTeacherDetail(Map<String, dynamic> teacher) {
    final name = [
      (teacher['teacher_name'] ?? '').toString(),
      (teacher['teacher_surname'] ?? '').toString(),
    ].where((part) => part.isNotEmpty).join(' ');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('รายละเอียดอาจารย์'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAvatar(teacher, radius: 56),
              const SizedBox(height: 16),
              Text(
                name.isEmpty ? 'ไม่ระบุชื่อ' : name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _detailRow('รหัสอาจารย์', teacher['teacher_id']),
              _detailRow('ชื่อ', teacher['teacher_name']),
              _detailRow('นามสกุล', teacher['teacher_surname']),
              _detailRow('รหัสสาขา', teacher['depart_id']),
              _detailRow('ชื่อไฟล์ภาพ', teacher['image_file']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text((value ?? '-').toString())),
        ],
      ),
    );
  }
}

/// แสดงรูปภาพเป็นวงกลมบน Flutter Web ด้วย HTML img element
/// กําหนด border-radius และ object-fit ที่ตัวรูปภาพโดยตรง
class TeacherCircleImage extends StatefulWidget {
  final String imageUrl;
  final double diameter;
  final Widget fallback;
  const TeacherCircleImage({
    super.key,
    required this.imageUrl,
    required this.diameter,
    required this.fallback,
  });
  @override
  State<TeacherCircleImage> createState() => _TeacherCircleImageState();
}

class _TeacherCircleImageState extends State<TeacherCircleImage> {
  static int _nextViewId = 0;
  late final String _viewType;
  late final html.ImageElement _imageElement;
  bool _hasError = false;
  @override
  void initState() {
    super.initState();
    _viewType = 'teacher-circle-image-${_nextViewId++}';
    _imageElement = html.ImageElement()
      ..src = widget.imageUrl
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.display = 'block'
      ..style.objectFit = 'cover'
      ..style.objectPosition = 'center'
      ..style.borderRadius = '50%'
      ..style.overflow = 'hidden';
    _imageElement.onError.listen((_) {
      if (mounted) {
        setState(() => _hasError = true);
      }
      debugPrint('Teacher image load error: ${widget.imageUrl}');
    });
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _imageElement,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.diameter,
      height: widget.diameter,
      child: ClipOval(
        child: _hasError
            ? Center(child: widget.fallback)
            : HtmlElementView(viewType: _viewType),
      ),
    );
  }
}
