import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/database_config.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _keyUserId = 'user_id';
  static const String _keyUsername = 'username';
  static const String _keyFullName = 'full_name';
  static const String _keyRole = 'role';
  static const String _keyIsLoggedIn = 'is_logged_in';

  // Hash รหัสผ่าน
  static String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Login
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      final hashedPassword = hashPassword(password);

      final results = await conn.query(
        'SELECT * FROM users WHERE username = ? AND password_hash = ? AND is_active = TRUE',
        [username, hashedPassword],
      );

      await conn.close();

      if (results.isEmpty) {
        return {
          'success': false,
          'message': 'ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง',
        };
      }

      final userData = results.first.fields;
      final user = UserModel.fromJson(userData);

      // บันทึกข้อมูลการล็อกอิน
      await _saveLoginData(user);

      return {
        'success': true,
        'message': 'เข้าสู่ระบบสำเร็จ',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // บันทึกข้อมูลการล็อกอิน
  static Future<void> _saveLoginData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, user.id!);
    await prefs.setString(_keyUsername, user.username);
    await prefs.setString(_keyFullName, user.fullName);
    await prefs.setString(_keyRole, user.role);
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  // ตรวจสอบสถานะการล็อกอิน
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // ดึงข้อมูลผู้ใช้ปัจจุบัน
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;

    if (!isLoggedIn) return null;

    return {
      'id': prefs.getInt(_keyUserId),
      'username': prefs.getString(_keyUsername),
      'full_name': prefs.getString(_keyFullName),
      'role': prefs.getString(_keyRole),
    };
  }

  // ดึง Role ของผู้ใช้
  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRole);
  }

  // ตรวจสอบว่าเป็น Admin หรือไม่
  static Future<bool> isAdmin() async {
    final role = await getUserRole();
    return role == 'admin';
  }

  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // เปลี่ยนรหัสผ่าน
  static Future<Map<String, dynamic>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      final oldHashedPassword = hashPassword(oldPassword);

      // ตรวจสอบรหัสผ่านเดิม
      final checkResults = await conn.query(
        'SELECT id FROM users WHERE id = ? AND password_hash = ?',
        [userId, oldHashedPassword],
      );

      if (checkResults.isEmpty) {
        await conn.close();
        return {
          'success': false,
          'message': 'รหัสผ่านเดิมไม่ถูกต้อง',
        };
      }

      // อัพเดทรหัสผ่านใหม่
      final newHashedPassword = hashPassword(newPassword);
      await conn.query(
        'UPDATE users SET password_hash = ?, updated_at = NOW() WHERE id = ?',
        [newHashedPassword, userId],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'เปลี่ยนรหัสผ่านสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // สร้างผู้ใช้ใหม่ (สำหรับ Admin)
  static Future<Map<String, dynamic>> createUser({
    required String username,
    required String password,
    required String fullName,
    required String role,
    String? email,
    String? phone,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบว่า username ซ้ำหรือไม่
      final checkResults = await conn.query(
        'SELECT id FROM users WHERE username = ?',
        [username],
      );

      if (checkResults.isNotEmpty) {
        await conn.close();
        return {
          'success': false,
          'message': 'ชื่อผู้ใช้นี้มีอยู่ในระบบแล้ว',
        };
      }

      final hashedPassword = hashPassword(password);

      await conn.query(
        '''INSERT INTO users 
        (username, password_hash, full_name, role, email, phone) 
        VALUES (?, ?, ?, ?, ?, ?)''',
        [username, hashedPassword, fullName, role, email, phone],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'สร้างผู้ใช้สำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ดึงรายชื่อผู้ใช้ทั้งหมด (สำหรับ Admin)
  static Future<List<UserModel>> getAllUsers() async {
    try {
      final conn = await DatabaseConfig.getConnection();
      final results = await conn.query(
        'SELECT * FROM users ORDER BY created_at DESC',
      );
      await conn.close();

      return results.map((row) => UserModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  // อัพเดทสถานะผู้ใช้
  static Future<Map<String, dynamic>> updateUserStatus({
    required int userId,
    required bool isActive,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      await conn.query(
        'UPDATE users SET is_active = ?, updated_at = NOW() WHERE id = ?',
        [isActive ? 1 : 0, userId],
      );
      await conn.close();

      return {
        'success': true,
        'message': isActive ? 'เปิดใช้งานผู้ใช้สำเร็จ' : 'ปิดใช้งานผู้ใช้สำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }
}