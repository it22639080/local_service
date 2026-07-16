import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._datasource);

  final CategoryRemoteDatasource _datasource;

  @override
  Future<List<CategoryModel>> fetchCategories() =>
      _datasource.fetchCategories();
}
