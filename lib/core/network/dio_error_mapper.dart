import 'package:dio/dio.dart';

String mapDioErrorToMessage(Object error) {
  if (error is DioException) {
    final response = error.response;
    final data = response?.data;

    if (data is Map && data['detail'] is String) {
      return data['detail'] as String;
    }

    if (data is Map && data.isNotEmpty) {
      final firstKey = data.keys.first;
      final value = data[firstKey];

      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
      if (value is String) {
        return value;
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'No se pudo contactar con el servidor. Intenta nuevamente.';
    }

    if (error.type == DioExceptionType.badResponse) {
      return 'Error al procesar la solicitud. Intenta nuevamente.';
    }

    return 'Ocurrió un error al comunicarse con el servidor.';
  }

  return 'Ocurrió un error inesperado. Intenta nuevamente.';
}
