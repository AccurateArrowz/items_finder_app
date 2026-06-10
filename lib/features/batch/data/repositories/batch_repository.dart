import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/core/services/connectivity/network_info.dart';
import 'package:lost_n_found/features/batch/data/datasources/local/batch_local_datasource.dart';
import 'package:lost_n_found/features/batch/data/datasources/remote/batch_remote_datasource.dart';
import 'package:lost_n_found/features/batch/data/models/batch_api_model.dart';
import 'package:lost_n_found/features/batch/data/models/batch_hive_model.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/repositories/batch_repository.dart';

final batchRepositoryProvider = Provider<IBatchRepository>((ref) {
  return BatchRepository(
    localDatasource: ref.read(batchLocalDatasourceProvider),
    remoteDatasource: ref.read(batchRemoteDatasourceProvider),
    networkInfo: ref.read(networkInfoProvider),
  );
});
 
class BatchRepository implements IBatchRepository {
  final IBatchDataSource _localDatasource;
  final IBatchRemoteDatasource _remoteDatasource;
  final INetworkInfo _networkInfo;
 
  BatchRepository({
    required IBatchDataSource localDatasource,
    required IBatchRemoteDatasource remoteDatasource,
    required INetworkInfo networkInfo,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource,
        _networkInfo = networkInfo;
 
  @override
  Future<Either<Failure, bool>> createBatch(BatchEntity entity) async {
    try {
      // entity lai model ma convert gara
      final model = BatchHiveModel.fromEntity(entity);
      final isOnline = await _networkInfo.isConnected;
      final result = isOnline
          ? await _remoteDatasource.createBatch(BatchApiModel.fromEntity(entity))
          : await _localDatasource.createBatch(model);
 
      if (result) {
        return const Right(true);
      }
 
      return Left(LocalDatabaseFailure(message: 'Failed to create batch'));
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }
 
  @override
  Future<Either<Failure, List<BatchEntity>>> getAllBatches() async {
    try {
      final isOnline = await _networkInfo.isConnected;
      final entities = isOnline
          ? BatchApiModel.toEntityList(await _remoteDatasource.getAllBatches())
          : BatchHiveModel.toEntityList(await _localDatasource.getAllBatches());
      return Right(entities);
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }
 
  @override
  Future<Either<Failure, BatchEntity>> getBatchById(String batchId) async {
    try {
      final isOnline = await _networkInfo.isConnected;
      final model = isOnline
          ? BatchHiveModel.fromEntity(
              (await _remoteDatasource.getBatchById(batchId)).toEntity(),
            )
          : await _localDatasource.getBatchById(batchId);
 
      final entity = model.toEntity();
 
      return Right(entity);
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }
 
  @override
  Future<Either<Failure, bool>> updateBatch(BatchEntity entity) async {
    try {
      final model = BatchHiveModel.fromEntity(entity);
      final isOnline = await _networkInfo.isConnected;
      final result = isOnline
          ? await _remoteDatasource.updateBatch(BatchApiModel.fromEntity(entity))
          : await _localDatasource.updateBatch(model);
 
      if (result) {
        return const Right(true);
      }
 
      return Left(LocalDatabaseFailure(message: 'Failed to update batch'));
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }
 
  @override
  Future<Either<Failure, bool>> deleteBatch(String batchId) async {
    try {
      final isOnline = await _networkInfo.isConnected;
      final result = isOnline
          ? await _remoteDatasource.deleteBatch(batchId)
          : await _localDatasource.deleteBatch(batchId);
 
      if (result) {
        return const Right(true);
      }
 
      return Left(LocalDatabaseFailure(message: 'Failed to delete batch'));
    } catch (e) {
      return Left(LocalDatabaseFailure(message: e.toString()));
    }
  }
}
