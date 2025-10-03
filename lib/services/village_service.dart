import '../config/database_config.dart';
import '../models/user_model.dart';

class VillageService {
  // ดึงรายการหมู่บ้านทั้งหมด
  static Future<List<VillageModel>> getAllVillages({bool activeOnly = false}) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      
      String query = 'SELECT * FROM villages';
      if (activeOnly) {
        query += ' WHERE is_active = TRUE';
      }
      query += ' ORDER BY village_name';
      
      final results = await conn.query(query);
      await conn.close();

      return results.map((row) => VillageModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error fetching villages: $e');
      return [];
    }
  }

  // ดึงข้อมูลหมู่บ้านตาม ID
  static Future<VillageModel?> getVillageById(int id) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      final results = await conn.query(
        'SELECT * FROM villages WHERE id = ?',
        [id],
      );
      await conn.close();

      if (results.isEmpty) return null;
      return VillageModel.fromJson(results.first.fields);
    } catch (e) {
      print('Error fetching village: $e');
      return null;
    }
  }

  // เพิ่มหมู่บ้านใหม่
  static Future<Map<String, dynamic>> createVillage({
    required String villageCode,
    required String villageName,
    String? address,
    String? province,
    String? district,
    String? phone,
    int? adminUserId,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบรหัสหมู่บ้านซ้ำ
      final checkResults = await conn.query(
        'SELECT id FROM villages WHERE village_code = ?',
        [villageCode],
      );

      if (checkResults.isNotEmpty) {
        await conn.close();
        return {
          'success': false,
          'message': 'รหัสหมู่บ้านนี้มีอยู่ในระบบแล้ว',
        };
      }

      // เพิ่มข้อมูล
      final result = await conn.query(
        '''INSERT INTO villages 
        (village_code, village_name, address, province, district, phone, admin_user_id) 
        VALUES (?, ?, ?, ?, ?, ?, ?)''',
        [villageCode, villageName, address, province, district, phone, adminUserId],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'เพิ่มหมู่บ้านสำเร็จ',
        'id': result.insertId,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // อัพเดทข้อมูลหมู่บ้าน
  static Future<Map<String, dynamic>> updateVillage({
    required int id,
    required String villageCode,
    required String villageName,
    String? address,
    String? province,
    String? district,
    String? phone,
    int? adminUserId,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบรหัสหมู่บ้านซ้ำ (ยกเว้นรหัสของตัวเอง)
      final checkResults = await conn.query(
        'SELECT id FROM villages WHERE village_code = ? AND id != ?',
        [villageCode, id],
      );

      if (checkResults.isNotEmpty) {
        await conn.close();
        return {
          'success': false,
          'message': 'รหัสหมู่บ้านนี้มีอยู่ในระบบแล้ว',
        };
      }

      // อัพเดทข้อมูล
      await conn.query(
        '''UPDATE villages 
        SET village_code = ?, village_name = ?, address = ?, 
            province = ?, district = ?, phone = ?, admin_user_id = ?,
            updated_at = NOW()
        WHERE id = ?''',
        [villageCode, villageName, address, province, district, phone, adminUserId, id],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'อัพเดทหมู่บ้านสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ลบหมู่บ้าน (Soft Delete)
  static Future<Map<String, dynamic>> deleteVillage(int id) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบว่ามีผู้อยู่อาศัยหรือไม่
      final residentCheck = await conn.query(
        'SELECT COUNT(*) as count FROM residents WHERE village_id = ? AND is_active = TRUE',
        [id],
      );

      final residentCount = residentCheck.first.fields['count'] ?? 0;
      
      if (residentCount > 0) {
        await conn.close();
        return {
          'success': false,
          'message': 'ไม่สามารถลบได้ เนื่องจากมีผู้อยู่อาศัย $residentCount คน',
        };
      }

      // Soft Delete - เปลี่ยนสถานะเป็นไม่ใช้งาน
      await conn.query(
        'UPDATE villages SET is_active = FALSE, updated_at = NOW() WHERE id = ?',
        [id],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'ลบหมู่บ้านสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // เปลี่ยนสถานะการใช้งาน
  static Future<Map<String, dynamic>> toggleVillageStatus(int id, bool isActive) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      await conn.query(
        'UPDATE villages SET is_active = ?, updated_at = NOW() WHERE id = ?',
        [isActive ? 1 : 0, id],
      );
      await conn.close();

      return {
        'success': true,
        'message': isActive ? 'เปิดใช้งานหมู่บ้านสำเร็จ' : 'ปิดใช้งานหมู่บ้านสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ดึงสถิติของหมู่บ้าน
  static Future<Map<String, dynamic>> getVillageStats(int villageId) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // จำนวนผู้อยู่อาศัย
      final residentResult = await conn.query(
        'SELECT COUNT(*) as count FROM residents WHERE village_id = ? AND is_active = TRUE',
        [villageId],
      );
      final residentCount = residentResult.first.fields['count'] ?? 0;

      // จำนวนการเข้าออกวันนี้
      final accessResult = await conn.query(
        'SELECT COUNT(*) as count FROM access_logs WHERE village_id = ? AND DATE(check_in_time) = CURDATE()',
        [villageId],
      );
      final todayAccess = accessResult.first.fields['count'] ?? 0;

      // จำนวนคนที่อยู่ภายในตอนนี้
      final insideResult = await conn.query(
        'SELECT COUNT(*) as count FROM access_logs WHERE village_id = ? AND check_out_time IS NULL',
        [villageId],
      );
      final currentInside = insideResult.first.fields['count'] ?? 0;

      await conn.close();

      return {
        'success': true,
        'residents': residentCount,
        'todayAccess': todayAccess,
        'currentInside': currentInside,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ค้นหาหมู่บ้าน
  static Future<List<VillageModel>> searchVillages(String keyword) async {
    try {
      final conn = await DatabaseConfig.getConnection();
      final results = await conn.query(
        '''SELECT * FROM villages 
        WHERE (village_code LIKE ? OR village_name LIKE ? OR province LIKE ? OR district LIKE ?)
        ORDER BY village_name''',
        ['%$keyword%', '%$keyword%', '%$keyword%', '%$keyword%'],
      );
      await conn.close();

      return results.map((row) => VillageModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error searching villages: $e');
      return [];
    }
  }
}