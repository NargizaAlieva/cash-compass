import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/assistant/data/models/assistant_models.dart';

abstract class AssistantRemoteDataSource {
  Future<TransactionSuggestionModel> suggestTransaction(String text);

  Future<MonthAdviceModel> getMonthAdvice(String month);

  Future<CategorySuggestionsModel> suggestCategories(
    String kind,
    List<String> notes,
  );
}

class AssistantRemoteDataSourceImpl implements AssistantRemoteDataSource {
  const AssistantRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<TransactionSuggestionModel> suggestTransaction(String text) async {
    final data = await _api.post('/ai/transaction', data: {'text': text});
    return TransactionSuggestionModel(data as Map<String, dynamic>);
  }

  @override
  Future<MonthAdviceModel> getMonthAdvice(String month) async {
    final data = await _api.get('/ai/advice', query: {'month': month});
    return MonthAdviceModel(data as Map<String, dynamic>);
  }

  @override
  Future<CategorySuggestionsModel> suggestCategories(
    String kind,
    List<String> notes,
  ) async {
    final data = await _api.post(
      '/ai/categories',
      data: {'kind': kind, 'notes': notes},
    );
    return CategorySuggestionsModel(data as Map<String, dynamic>);
  }
}
