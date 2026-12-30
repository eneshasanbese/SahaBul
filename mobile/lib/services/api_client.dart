import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';

/// Backend'e JSON istekleri gönderir. Başarısız istek yalnız [AppError] fırlatır.
class ApiClient {
  /// [adapter] testlerde gerçek bağlantının yerini alır.
  ApiClient({
    required String baseUrl,
    required this._token,
    required this._onExpired,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 15),
           sendTimeout: const Duration(minutes: 3),
           receiveTimeout: const Duration(minutes: 3),
           headers: {HttpHeaders.acceptHeader: 'application/json'},
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;
  final String? Function() _token;
  final void Function(String token) _onExpired;

  @visibleForTesting
  BaseOptions get options => _dio.options;

  /// Fotoğrafın adresi; [thumbnail] listeler için küçük kopyasıdır.
  String photoUrl(int id, {bool thumbnail = false}) =>
      '${_dio.options.baseUrl}/api/photos/$id${thumbnail ? '/thumbnail' : ''}';

  /// Cevap `Map` veya `List` olarak, gövdesizse `null` olarak döner.
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) => _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) => _send('PUT', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) => _send('PATCH', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) => _send('DELETE', path, body: body);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    final token = _token();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token'},
        ),
      );
      return _readBody(response.data);
    } on DioException catch (exception) {
      final error = _toAppError(exception);
      if (token != null && error is ApiError && error.status == HttpStatus.unauthorized) {
        _onExpired(token);
      }
      throw error;
    }
  }

  dynamic _readBody(dynamic data) => switch (data) {
    null || '' => null,
    Map() || List() => data,
    // Uyanan backend JSON yerine 200 ile bekleme sayfası döndürebilir.
    _ => throw const ServerError(),
  };

  AppError _toAppError(DioException exception) {
    if (exception.response case final response?) return _toResponseError(response);
    return switch (exception.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.badCertificate => const ConnectionError(),
      // Bağlantı kurulduktan sonra koptu.
      DioExceptionType.unknown when exception.error is IOException => const ConnectionError(),
      _ => const ServerError(),
    };
  }

  AppError _toResponseError(Response<dynamic> response) {
    final status = response.statusCode!;
    if (status >= HttpStatus.internalServerError) return const ServerError();
    return switch (response.data) {
      final Map<String, dynamic> body && {'code': final String code} => ApiError(
        status: status,
        code: code,
        fieldErrors: _readFieldErrors(body['fieldErrors']),
        body: body,
      ),
      _ => const ServerError(),
    };
  }

  Map<String, String> _readFieldErrors(dynamic rows) => {
    if (rows is List)
      for (final row in rows)
        if (row case {'field': final String field, 'message': final String message}) field: message,
  };
}
