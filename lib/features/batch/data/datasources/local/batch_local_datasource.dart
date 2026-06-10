import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:lost_n_found/core/constants/hive_table_constant.dart';
import 'package:lost_n_found/core/services/hive/hive_service.dart';
import 'package:lost_n_found/features/batch/data/datasources/remote/batch_datasource.dart';
import 'package:lost_n_found/features/batch/data/models/batch_hive_model.dart';

final batchLocalDatasourceProvider= Provider<BatchLocalDatasource>((ref){
  return BatchLocalDatasource(hiveService: ref.read(hiveServiceProvider));
});

class BatchLocalDatasource implements IBatchDataSource{
  final HiveService _hiveService;

  BatchLocalDatasource({required HiveService hiveService})
    : _hiveService=hiveService;

  @override
  Future<bool> createBatch(BatchHiveModel entity) async{
    try{
      await _hiveService.createBatch(entity);
      return true;
    }catch(e){
      return false;
    }
  }

  @override
  Future<bool> deleteBatch(String batchId) async {
    try {
      final box = Hive.box<BatchHiveModel>(HiveTableConstant.batchTable);
      await box.delete(batchId);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<BatchHiveModel>> getAllBatches() async{
   try{
    return _hiveService.getAllBatches();
   }catch(e){
    return [];
   }
  }

  @override
  Future<BatchHiveModel> getBatchById(String batchId) async {
    try {
      final model = await _hiveService.getBatchById(batchId);
      if (model != null) return model;
      throw Exception('Batch not found');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> updateBatch(BatchHiveModel entity) async {
    try {
      await _hiveService.updateBatch(entity);
      return true;
    } catch (e) {
      return false;
    }
  }
}
