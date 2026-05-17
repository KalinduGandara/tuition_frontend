import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../models/payment_transaction.dart';
import '../repositories/payment_repository.dart';

/// State machine for the payments feature.
///
/// Exposes:
///  * [transactions]       - the loaded list
///  * [isLoading]          - true while a fetch is in flight
///  * [isSubmitting]       - true while recording a new payment
///  * [errorMessage]       - last error surfaced to UI (null when healthy)
///  * [activeCenterFilter] - the filter the current list was loaded with
class PaymentProvider extends ChangeNotifier {
  PaymentProvider(this._repository);

  final PaymentRepository _repository;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------
  List<PaymentTransaction> _transactions = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _activeCenterFilter;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  List<PaymentTransaction> get transactions =>
      List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get activeCenterFilter => _activeCenterFilter;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _transactions.isEmpty;

  /// Aggregate amount currently visible in the list (useful for dashboards).
  double get totalCollected => _transactions
      .where((t) => t.status.isSettled)
      .fold<double>(0, (sum, t) => sum + t.amount);

  double get totalOutstanding => _transactions
      .where((t) => !t.status.isSettled)
      .fold<double>(0, (sum, t) => sum + t.amount);

  // ---------------------------------------------------------------------------
  // Operations
  // ---------------------------------------------------------------------------

  /// Loads transactions, optionally scoped to a single center (used by
  /// Center Managers and by the Admin dashboard's filter dropdown).
  Future<void> fetchPaymentHistory({String? centerId, String? studentId}) async {
    _isLoading = true;
    _errorMessage = null;
    _activeCenterFilter = centerId;
    notifyListeners();

    try {
      _transactions = await _repository.fetchPaymentHistory(
        centerId: centerId,
        studentId: studentId,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
      _transactions = const [];
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
      _transactions = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// POSTs a new payment then prepends it to the in-memory list so the UI
  /// reflects the change without a full refetch.
  ///
  /// Returns `true` on success.
  Future<bool> recordStudentPayment(Map<String, dynamic> data) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.recordStudentPayment(data);
      _transactions = [created, ..._transactions];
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

  /// Optimistic delete: removes locally first, restores on failure.
  Future<bool> deletePayment(String id) async {
    final previous = _transactions;
    _transactions = _transactions.where((t) => t.id != id).toList();
    notifyListeners();

    try {
      await _repository.deletePayment(id);
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _transactions = previous;
      notifyListeners();
      return false;
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
      _transactions = previous;
      notifyListeners();
      return false;
    }
  }

  /// Clear the current error so the UI can dismiss banners.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
