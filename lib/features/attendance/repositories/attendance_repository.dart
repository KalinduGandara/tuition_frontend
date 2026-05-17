import 'package:dio/dio.dart';

import '../../../core/error/error_mapper.dart';
import '../models/attendance_record.dart';

class AttendanceRepository {
  AttendanceRepository(this._dio);

  final Dio _dio;

  /// Loads the roster for a class + session date, with any existing marks.
  Future<List<AttendanceRecord>> fetchRoster({
    required String classId,
    required DateTime date,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/attendance/roster',
        queryParameters: {
          'classId': classId,
          'date': date.toIso8601String(),
        },
      );
      return (response.data ?? const [])
          .cast<Map<String, dynamic>>()
          .map(AttendanceRecord.fromJson)
          .toList();
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }

  Future<void> submitAttendance({
    required String classId,
    required DateTime date,
    required List<AttendanceRecord> records,
  }) async {
    try {
      await _dio.post<void>(
        '/attendance/submit',
        data: {
          'classId': classId,
          'date': date.toIso8601String(),
          'records': records.map((r) => r.toJson()).toList(),
        },
      );
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }
}
