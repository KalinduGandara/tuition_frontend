import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../models/center.dart';
import '../repositories/center_repository.dart';

class CenterProvider extends ChangeNotifier {
  CenterProvider(this._repository);

  final CenterRepository _repository;

  List<TuitionCenter> _centers = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TuitionCenter> get centers => List.unmodifiable(_centers);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCenters() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _centers = await _repository.fetchCenters();
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e, st) {
      _errorMessage = ErrorMapper.map(e, st).message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
