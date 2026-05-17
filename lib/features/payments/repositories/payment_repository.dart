import 'package:dio/dio.dart';

import '../../../core/error/error_mapper.dart';
import '../models/payment_transaction.dart';

/// Network gateway for payment endpoints. Owns the contract with the API,
/// returning typed [PaymentTransaction] objects.
class PaymentRepository {
  PaymentRepository(this._dio);

  final Dio _dio;

  /// Returns transactions, optionally filtered server-side by [centerId].
  /// Center Managers MUST pass their assigned [centerId] so the backend
  /// enforces row-level scoping.
  Future<List<PaymentTransaction>> fetchPaymentHistory({
    String? centerId,
    String? studentId,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/payments',
        queryParameters: {
          if (centerId != null) 'centerId': centerId,
          if (studentId != null) 'studentId': studentId,
        },
      );
      final data = response.data ?? const [];
      return data
          .cast<Map<String, dynamic>>()
          .map(PaymentTransaction.fromJson)
          .toList(growable: false);
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }

  Future<PaymentTransaction> recordStudentPayment(
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/payments',
        data: payload,
      );
      return PaymentTransaction.fromJson(response.data!);
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }

  Future<void> deletePayment(String id) async {
    try {
      await _dio.delete<void>('/payments/$id');
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }
}
