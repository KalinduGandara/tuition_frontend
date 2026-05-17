/// Named route constants - keep all paths in one place to avoid typos.
class AppRoutes {
  AppRoutes._();

  static const login = '/login';

  // Teacher Admin
  static const adminDashboard = '/admin';
  static const adminCenters = '/admin/centers';
  static const adminClasses = '/admin/classes';
  static const adminPayments = '/admin/payments';
  static const adminExams = '/admin/exams';

  // Center Manager
  static const managerHome = '/manager';
  static const managerAttendance = '/manager/attendance';
  static const managerPayments = '/manager/payments';
  static const managerExams = '/manager/exams';

  // Student
  static const studentHome = '/student';
  static const studentAttendance = '/student/attendance';
  static const studentPayments = '/student/payments';
  static const studentExams = '/student/exams';

  static const forbidden = '/forbidden';
}
