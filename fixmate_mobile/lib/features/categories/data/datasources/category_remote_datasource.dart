import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';

class CategoryRemoteDatasource {
  CategoryRemoteDatasource(this._client);

  final DioClient _client;

  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _client.get<Map<String, dynamic>>(
      ApiConstants.categories,
    );
    final data = response.data?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();
    }
    return [];
  }
}
