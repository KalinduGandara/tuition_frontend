import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../models/attendance_record.dart';
import '../models/attendance_status.dart';
import '../repositories/attendance_repository.dart';

class AttendanceProvider extends ChangeNotifier {
  AttendanceProvider(this._repository);

  final AttendanceRepository _repository;

  List<AttendanceRecord> _roster = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _classId;
  DateTime _date = DateTime.now();

  List<AttendanceRecord> get roster => List.unmodifiable(_roster);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  DateTime get date => _date;

  int get presentCount => _roster.where((r) => r.status.isPresent).length;
  int get absentCount => _roster.where((r) => r.status.isAbsent).length;
  bool get allPresent =>
      _roster.isNotEmpty && _roster.every((r) => r.status.isPresent);

  Future<void> loadRoster({
    required String classId,
    DateTime? date,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _classId = classId;
    _date = date ?? DateTime.now();
    notifyListeners();

    try {
      _roster = await _repository.fetchRoster(classId: classId, date: _date);
    } on AppException catch (e) {
      _errorMessage = e.message;
      _roster = [];
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
      _roster = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatus(String studentId, AttendanceStatus status) {
    final index = _roster.indexWhere((r) => r.studentId == studentId);
    if (index == -1) return;
    _roster[index] = _roster[index].copyWith(status: status);
    notifyListeners();
  }

  /// Master toggle - flips every student to present (or back to absent).
  void markAllPresent(bool present) {
    final next = present ? AttendanceStatus.present : AttendanceStatus.absent;
    _roster = _roster.map((r) => r.copyWith(status: next)).toList();
    notifyListeners();
  }

  Future<bool> submit() async {
    final classId = _classId;
    if (classId == null) return false;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.submitAttendance(
        classId: classId,
        date: _date,
        records: _roster,
      );
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Test/demo helper - seed an in-memory roster without hitting the network.
  /// Useful for previewing the AttendanceSheetScreen on first run.
  @visibleForTesting
  void seedRoster(List<AttendanceRecord> seed) {
    _roster = List.of(seed);
    notifyListeners();
  }
}
