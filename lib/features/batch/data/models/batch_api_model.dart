import '../../domain/entities/batch_entity.dart';

class BatchApiModel {
  final String? batchId;
  final String batchName;
  final String? status;

  const BatchApiModel({
    this.batchId,
    required this.batchName,
    this.status,
  });

  factory BatchApiModel.fromJson(Map<String, dynamic> json) {
    return BatchApiModel(
      batchId: json['batchId']?.toString(),
      batchName: json['batchName']?.toString() ?? '',
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'batchName': batchName,
      'status': status,
    };
  }

  BatchEntity toEntity() {
    return BatchEntity(
      batchId: batchId,
      batchName: batchName,
      status: status,
    );
  }

  factory BatchApiModel.fromEntity(BatchEntity entity) {
    return BatchApiModel(
      batchId: entity.batchId,
      batchName: entity.batchName,
      status: entity.status,
    );
  }

  static List<BatchEntity> toEntityList(List<BatchApiModel> models) {
    return models.map((model) => model.toEntity()).toList();
  }
}
