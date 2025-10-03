import '../config/database_config.dart';
import '../models/user_model.dart';

class ResidentService {
  // ดึงรายการผู้อยู่อาศัย
  static Future<List<ResidentModel>> getAllResidents({
    int? villageId,
    bool activeOnly = true,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      String query = 'SELECT * FROM residents WHERE 1=1';
      List<dynamic> params = [];

      if (villageId != null) {
        query += ' AND village_id = ?';
        params.add(villageId);
      }

      if (activeOnly) {
        query += ' AND is_active = TRUE';
      }

      query += ' ORDER BY full_name';

      final results = await conn.query(query, params);
      await conn.close();

      return results.map((row) => ResidentModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error fetching residents: $e');
      return [];
    }
  }

  // ค้นหาผู้อยู่อาศัย
  static Future<List<ResidentModel>> searchResidents({
    required String keyword,
    int? villageId,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      String query = '''
        SELECT * FROM residents 
        WHERE (full_name LIKE ? OR citizen_id LIKE ? OR phone LIKE ? OR vehicle_plate LIKE ?)
        AND is_active = TRUE
      ''';

      List<dynamic> params = [
        '%$keyword%',
        '%$keyword%',
        '%$keyword%',
        '%$keyword%',
      ];

      if (villageId != null) {
        query += ' AND village_id = ?';
        params.add(villageId);
      }

      query += ' ORDER BY full_name LIMIT 20';

      final results = await conn.query(query, params);
      await conn.close();

      return results.map((row) => ResidentModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error searching residents: $e');
      return [];
    }
  }

  // เพิ่มผู้อยู่อาศัย
  static Future<Map<String, dynamic>> createResident({
    required int villageId,
    String? citizenId,
    required String fullName,
    String? houseNumber,
    String? phone,
    String? vehiclePlate,
    String? photoUrl,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบเลขบัตรประชาชนซ้ำ
      if (citizenId != null && citizenId.isNotEmpty) {
        final checkResult = await conn.query(
          'SELECT id FROM residents WHERE citizen_id = ? AND village_id = ?',
          [citizenId, villageId],
        );

        if (checkResult.isNotEmpty) {
          await conn.close();
          return {
            'success': false,
            'message': 'เลขบัตรประชาชนนี้มีอยู่ในระบบแล้ว',
          };
        }
      }

      final result = await conn.query(
        '''INSERT INTO residents 
        (village_id, citizen_id, full_name, house_number, phone, vehicle_plate, photo_url) 
        VALUES (?, ?, ?, ?, ?, ?, ?)''',
        [villageId, citizenId, fullName, houseNumber, phone, vehiclePlate, photoUrl],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'เพิ่มผู้อยู่อาศัยสำเร็จ',
        'id': result.insertId,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // อัพเดทผู้อยู่อาศัย
  static Future<Map<String, dynamic>> updateResident({
    required int id,
    required int villageId,
    String? citizenId,
    required String fullName,
    String? houseNumber,
    String? phone,
    String? vehiclePlate,
    String? photoUrl,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบเลขบัตรประชาชนซ้ำ
      if (citizenId != null && citizenId.isNotEmpty) {
        final checkResult = await conn.query(
          'SELECT id FROM residents WHERE citizen_id = ? AND village_id = ? AND id != ?',
          [citizenId, villageId, id],
        );

        if (checkResult.isNotEmpty) {
          await conn.close();
          return {
            'success': false,
            'message': 'เลขบัตรประชาชนนี้มีอยู่ในระบบแล้ว',
          };
        }
      }

      await conn.query(
        '''UPDATE residents 
        SET village_id = ?, citizen_id = ?, full_name = ?, house_number = ?, 
            phone = ?, vehicle_plate = ?, photo_url = ?, updated_at = NOW()
        WHERE id = ?''',
        [villageId, citizenId, fullName, houseNumber, phone, vehiclePlate, photoUrl, id],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'อัพเดทผู้อยู่อาศัยสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ลบผู้อยู่อาศัย (Soft Delete)
  static Future<Map<String, dynamic>> deleteResident(int id) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      await conn.query(
        'UPDATE residents SET is_active = FALSE, updated_at = NOW() WHERE id = ?',
        [id],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'ลบผู้อยู่อาศัยสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ดึงข้อมูลผู้อยู่อาศัยตาม ID
  static Future<ResidentModel?> getResidentById(int id) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      final results = await conn.query(
        'SELECT * FROM residents WHERE id = ?',
        [id],
      );
      await conn.close();

      if (results.isEmpty) return null;
      return ResidentModel.fromJson(results.first.fields);
    } catch (e) {
      print('Error fetching resident: $e');
      return null;
    }
  }
}

class VisitorService {
  // สร้างผู้มาติดต่อ
  static Future<Map<String, dynamic>> createVisitor({
    required String fullName,
    String? citizenId,
    String? phone,
    String? vehiclePlate,
    String? photoUrl,
    String? purpose,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      final result = await conn.query(
        '''INSERT INTO visitors 
        (full_name, citizen_id, phone, vehicle_plate, photo_url, purpose) 
        VALUES (?, ?, ?, ?, ?, ?)''',
        [fullName, citizenId, phone, vehiclePlate, photoUrl, purpose],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'บันทึกผู้มาติดต่อสำเร็จ',
        'id': result.insertId,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ค้นหาผู้มาติดต่อเดิม
  static Future<List<VisitorModel>> searchVisitors(String keyword) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      final results = await conn.query(
        '''SELECT * FROM visitors 
        WHERE full_name LIKE ? OR citizen_id LIKE ? OR phone LIKE ?
        ORDER BY created_at DESC LIMIT 10''',
        ['%$keyword%', '%$keyword%', '%$keyword%'],
      );

      await conn.close();

      return results.map((row) => VisitorModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error searching visitors: $e');
      return [];
    }
  }
}