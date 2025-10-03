import '../config/database_config.dart';
import '../models/user_model.dart';
import 'package:intl/intl.dart';

class AccessLogService {
  // บันทึกเข้า (Check In)
  static Future<Map<String, dynamic>> checkIn({
    required int villageId,
    int? residentId,
    int? visitorId,
    required String accessType, // 'resident' or 'visitor'
    String? vehiclePlate,
    String? purpose,
    String? notes,
    required int createdByUserId,
    String? gateLocation,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบว่ายังไม่ได้ Check Out หรือยัง
      String checkQuery = '';
      List<dynamic> checkParams = [];

      if (residentId != null) {
        checkQuery = '''
          SELECT id FROM access_logs 
          WHERE resident_id = ? AND check_out_time IS NULL
          ORDER BY check_in_time DESC LIMIT 1
        ''';
        checkParams = [residentId];
      } else if (visitorId != null) {
        checkQuery = '''
          SELECT id FROM access_logs 
          WHERE visitor_id = ? AND check_out_time IS NULL
          ORDER BY check_in_time DESC LIMIT 1
        ''';
        checkParams = [visitorId];
      }

      if (checkQuery.isNotEmpty) {
        final existing = await conn.query(checkQuery, checkParams);
        if (existing.isNotEmpty) {
          await conn.close();
          return {
            'success': false,
            'message': 'บุคคลนี้ยังไม่ได้ Check Out ครั้งก่อน',
          };
        }
      }

      // บันทึกเข้า
      final result = await conn.query(
        '''INSERT INTO access_logs 
        (village_id, resident_id, visitor_id, access_type, vehicle_plate, 
         purpose, notes, created_by_user_id, gate_location, check_in_time) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())''',
        [
          villageId,
          residentId,
          visitorId,
          accessType,
          vehiclePlate,
          purpose,
          notes,
          createdByUserId,
          gateLocation,
        ],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'บันทึกเข้าสำเร็จ',
        'id': result.insertId,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // บันทึกออก (Check Out)
  static Future<Map<String, dynamic>> checkOut({
    required int accessLogId,
    String? notes,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      // ตรวจสอบว่ามี Log นี้หรือไม่
      final checkResult = await conn.query(
        'SELECT id, check_out_time FROM access_logs WHERE id = ?',
        [accessLogId],
      );

      if (checkResult.isEmpty) {
        await conn.close();
        return {
          'success': false,
          'message': 'ไม่พบข้อมูลการเข้า',
        };
      }

      final existingLog = checkResult.first.fields;
      if (existingLog['check_out_time'] != null) {
        await conn.close();
        return {
          'success': false,
          'message': 'บันทึกออกแล้ว',
        };
      }

      // บันทึกออก
      await conn.query(
        '''UPDATE access_logs 
        SET check_out_time = NOW(), notes = CONCAT(COALESCE(notes, ''), ?)
        WHERE id = ?''',
        [notes != null ? '\n$notes' : '', accessLogId],
      );

      await conn.close();

      return {
        'success': true,
        'message': 'บันทึกออกสำเร็จ',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // ดึงรายการที่ยังไม่ Check Out
  static Future<List<AccessLogModel>> getActiveAccessLogs({int? villageId}) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      String query = '''
        SELECT 
          al.*,
          COALESCE(r.full_name, v.full_name) as person_name,
          vil.village_name
        FROM access_logs al
        LEFT JOIN residents r ON al.resident_id = r.id
        LEFT JOIN visitors v ON al.visitor_id = v.id
        LEFT JOIN villages vil ON al.village_id = vil.id
        WHERE al.check_out_time IS NULL
      ''';

      List<dynamic> params = [];
      if (villageId != null) {
        query += ' AND al.village_id = ?';
        params.add(villageId);
      }

      query += ' ORDER BY al.check_in_time DESC';

      final results = await conn.query(query, params);
      await conn.close();

      return results.map((row) => AccessLogModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error fetching active logs: $e');
      return [];
    }
  }

  // ดึงประวัติการเข้าออก
  static Future<List<AccessLogModel>> getAccessHistory({
    int? villageId,
    DateTime? startDate,
    DateTime? endDate,
    String? accessType,
    int? limit = 50,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      String query = '''
        SELECT 
          al.*,
          COALESCE(r.full_name, v.full_name) as person_name,
          vil.village_name
        FROM access_logs al
        LEFT JOIN residents r ON al.resident_id = r.id
        LEFT JOIN visitors v ON al.visitor_id = v.id
        LEFT JOIN villages vil ON al.village_id = vil.id
        WHERE 1=1
      ''';

      List<dynamic> params = [];

      if (villageId != null) {
        query += ' AND al.village_id = ?';
        params.add(villageId);
      }

      if (startDate != null) {
        query += ' AND DATE(al.check_in_time) >= ?';
        params.add(DateFormat('yyyy-MM-dd').format(startDate));
      }

      if (endDate != null) {
        query += ' AND DATE(al.check_in_time) <= ?';
        params.add(DateFormat('yyyy-MM-dd').format(endDate));
      }

      if (accessType != null) {
        query += ' AND al.access_type = ?';
        params.add(accessType);
      }

      query += ' ORDER BY al.check_in_time DESC';

      if (limit != null) {
        query += ' LIMIT ?';
        params.add(limit);
      }

      final results = await conn.query(query, params);
      await conn.close();

      return results.map((row) => AccessLogModel.fromJson(row.fields)).toList();
    } catch (e) {
      print('Error fetching access history: $e');
      return [];
    }
  }

  // สถิติรายวัน
  static Future<Map<String, dynamic>> getDailyStats({
    required DateTime date,
    int? villageId,
  }) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      String dateStr = DateFormat('yyyy-MM-dd').format(date);
      
      String query = '''
        SELECT 
          COUNT(*) as total_entries,
          COUNT(CASE WHEN access_type = 'resident' THEN 1 END) as resident_count,
          COUNT(CASE WHEN access_type = 'visitor' THEN 1 END) as visitor_count,
          COUNT(CASE WHEN check_out_time IS NOT NULL THEN 1 END) as checked_out,
          COUNT(CASE WHEN check_out_time IS NULL THEN 1 END) as still_inside
        FROM access_logs
        WHERE DATE(check_in_time) = ?
      ''';

      List<dynamic> params = [dateStr];

      if (villageId != null) {
        query += ' AND village_id = ?';
        params.add(villageId);
      }

      final results = await conn.query(query, params);
      await conn.close();

      if (results.isEmpty) {
        return {
          'success': false,
          'message': 'ไม่มีข้อมูล',
        };
      }

      final data = results.first.fields;

      return {
        'success': true,
        'totalEntries': data['total_entries'] ?? 0,
        'residentCount': data['resident_count'] ?? 0,
        'visitorCount': data['visitor_count'] ?? 0,
        'checkedOut': data['checked_out'] ?? 0,
        'stillInside': data['still_inside'] ?? 0,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'เกิดข้อผิดพลาด: $e',
      };
    }
  }

  // สถิติรายสัปดาห์
  static Future<List<Map<String, dynamic>>> getWeeklyStats({int? villageId}) async {
    try {
      final conn = await DatabaseConfig.getConnection();

      String query = '''
        SELECT 
          DATE(check_in_time) as date,
          COUNT(*) as total_entries,
          COUNT(CASE WHEN access_type = 'resident' THEN 1 END) as resident_count,
          COUNT(CASE WHEN access_type = 'visitor' THEN 1 END) as visitor_count
        FROM access_logs
        WHERE check_in_time >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
      ''';

      List<dynamic> params = [];

      if (villageId != null) {
        query += ' AND village_id = ?';
        params.add(villageId);
      }

      query += ' GROUP BY DATE(check_in_time) ORDER BY date';

      final results = await conn.query(query, params);
      await conn.close();

      return results.map((row) {
        final fields = row.fields;
        return {
          'date': fields['date'].toString(),
          'totalEntries': fields['total_entries'] ?? 0,
          'residentCount': fields['resident_count'] ?? 0,
          'visitorCount': fields['visitor_count'] ?? 0,
        };
      }).toList();
    } catch (e) {
      print('Error fetching weekly stats: $e');
      return [];
    }
  }
}