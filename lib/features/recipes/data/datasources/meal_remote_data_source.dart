import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../models/meal_dto.dart';

/// Pristup TheMealDB REST API-ju.
abstract interface class MealRemoteDataSource {
  Future<List<MealDto>> searchByName(String name);
  Future<List<MealSummaryDto>> filterByIngredient(String ingredient);
  Future<List<MealSummaryDto>> filterByCategory(String category);
  Future<MealDto?> lookup(String id);
  Future<MealDto?> random();
  Future<List<CategoryDto>> categories();
}

class MealRemoteDataSourceImpl implements MealRemoteDataSource {
  MealRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MealDto>> searchByName(String name) async {
    final list = await _getList('search.php', {'s': name.trim()}, 'meals');
    return list.map(MealDto.fromJson).toList();
  }

  @override
  Future<List<MealSummaryDto>> filterByIngredient(String ingredient) async {
    // API očekuje "chicken_breast" umesto "chicken breast".
    final value = ingredient.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
    final list = await _getList('filter.php', {'i': value}, 'meals');
    return list.map(MealSummaryDto.fromJson).toList();
  }

  @override
  Future<List<MealSummaryDto>> filterByCategory(String category) async {
    final list = await _getList('filter.php', {'c': category}, 'meals');
    return list.map(MealSummaryDto.fromJson).toList();
  }

  @override
  Future<MealDto?> lookup(String id) async {
    final list = await _getList('lookup.php', {'i': id}, 'meals');
    return list.isEmpty ? null : MealDto.fromJson(list.first);
  }

  @override
  Future<MealDto?> random() async {
    final list = await _getList('random.php', const {}, 'meals');
    return list.isEmpty ? null : MealDto.fromJson(list.first);
  }

  @override
  Future<List<CategoryDto>> categories() async {
    final list = await _getList('categories.php', const {}, 'categories');
    return list.map(CategoryDto.fromJson).where((c) => c.name.isNotEmpty).toList();
  }

  /// Vraća listu objekata iz odgovora. API za "nema rezultata" vraća
  /// `{"meals": null}` (ponekad i tekst), pa se sve što nije lista tretira kao prazno.
  Future<List<Map<String, dynamic>>> _getList(
    String path,
    Map<String, dynamic> query,
    String key,
  ) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      var data = response.data;
      if (data is String) data = data.isEmpty ? null : jsonDecode(data);
      if (data is! Map) return const [];
      final items = data[key];
      if (items is! List) return const [];
      return items
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    } on DioException catch (e) {
      throw NetworkFailure(_messageFor(e));
    } on FormatException {
      throw const NetworkFailure('Server je vratio neispravan odgovor.');
    }
  }

  String _messageFor(DioException e) => switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout =>
          'Server ne odgovara. Proverite vezu i pokušajte ponovo.',
        DioExceptionType.badResponse =>
          'Server je vratio grešku (${e.response?.statusCode}).',
        _ => const NetworkFailure().message,
      };
}
