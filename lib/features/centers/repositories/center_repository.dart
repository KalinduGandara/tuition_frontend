import 'package:dio/dio.dart';

import '../../../core/error/error_mapper.dart';
import '../models/center.dart';

class CenterRepository {
  CenterRepository(this._dio);

  final Dio _dio;

  Future<List<TuitionCenter>> fetchCenters() async {
    try {
      final response = await _dio.get<List<dynamic>>('/centers');
      return (response.data ?? const [])
          .cast<Map<String, dynamic>>()
          .map(TuitionCenter.fromJson)
          .toList();
    } catch (e, st) {
      throw ErrorMapper.map(e, st);
    }
  }
}
