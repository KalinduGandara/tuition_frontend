/// Per-student attendance state for a given session.
enum AttendanceStatus {
  present('PRESENT'),
  absent('ABSENT'),
  late('LATE'),
  excused('EXCUSED');

  const AttendanceStatus(this.wire);
  final String wire;

  static AttendanceStatus fromWire(String? value) =>
      AttendanceStatus.values.firstWhere(
        (s) => s.wire == value,
        orElse: () => AttendanceStatus.absent,
      );

  bool get isPresent => this == AttendanceStatus.present;
  bool get isAbsent => this == AttendanceStatus.absent;
}
