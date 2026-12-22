import 'package:dio/dio.dart';

import '../constants.dart';

Dio createDio() {
  return Dio(
    BaseOptions(
      baseUrl: AppConstants.mealDbBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      responseType: ResponseType.json,
    ),
  );
}
