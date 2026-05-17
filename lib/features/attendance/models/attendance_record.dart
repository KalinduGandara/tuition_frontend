import 'attendance_status.dart';

/// A single student entry on an attendance sheet.
class AttendanceRecord {
  AttendanceRecord({
    required this.studentId,
    required this.studentName,
    required this.status,
    this.note,
  });

  final String studentId;
  final String studentName;
  AttendanceStatus status;
  String? note;

  AttendanceRecord copyWith({AttendanceStatus? status, String? note}) {
    return AttendanceRecord(
      studentId: studentId,
      studentName: studentName,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      studentId: json['studentId'] as String,
      studentName: (json['studentName'] ?? '') as String,
      status: AttendanceStatus.fromWire(json['status'] as String?),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'status': status.wire,
        'note': note,
      };
}
