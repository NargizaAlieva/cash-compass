import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/statement_import/data/models/statement_model.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:dio/dio.dart';

abstract class StatementImportRemoteDataSource {
  Future<StatementPreviewModel> preview(int accountId, StatementFile file);

  Future<int> confirm(ImportRequestModel request);
}

class StatementImportRemoteDataSourceImpl
    implements StatementImportRemoteDataSource {
  const StatementImportRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<StatementPreviewModel> preview(
    int accountId,
    StatementFile file,
  ) async {
    final form = FormData.fromMap({
      'account_id': accountId,
      'file': MultipartFile.fromBytes(file.bytes, filename: file.name),
    });
    final data = await _api.post('/import/preview', data: form);
    return StatementPreviewModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<int> confirm(ImportRequestModel request) async {
    final data = await _api.post('/import/confirm', data: request.toJson());
    return (data as Map<String, dynamic>)['created'] as int;
  }
}
