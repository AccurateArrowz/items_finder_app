import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_client.dart';
import '../../models/batch_api_model.dart';

abstract interface class IBatchRemoteDatasource {
  Future<List<BatchApiModel>> getAllBatches();
  Future<BatchApiModel> getBatchById(String batchId);
  Future<bool> createBatch(BatchApiModel model);
  Future<bool> updateBatch(BatchApiModel model);
  Future<bool> deleteBatch(String batchId);
}

final batchRemoteDatasourceProvider = Provider<IBatchRemoteDatasource>((ref) {
  return BatchRemoteDatasource(dio: ref.read(dioProvider));
});

class BatchRemoteDatasource implements IBatchRemoteDatasource {
  final Dio _dio;

  BatchRemoteDatasource({required Dio dio}) : _dio = dio;

  @override
  Future<bool> createBatch(BatchApiModel model) async {
    await _dio.post('batch', data: model.toJson());
    return true;
  }

  @override
  Future<bool> deleteBatch(String batchId) async {
    await _dio.delete('batch/$batchId');
    return true;
  }

  @override
  Future<List<BatchApiModel>> getAllBatches() async {
    final response = await _dio.get('batch');
    final data = response.data;
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(BatchApiModel.fromJson)
          .toList();
    }
    return [];
  }

  @override
  Future<BatchApiModel> getBatchById(String batchId) async {
    final response = await _dio.get('batch/$batchId');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return BatchApiModel.fromJson(data);
    }
    throw StateError('Invalid batch response');
  }

  @override
  Future<bool> updateBatch(BatchApiModel model) async {
    await _dio.put('batch/${model.batchId}', data: model.toJson());
    return true;
  }
}
