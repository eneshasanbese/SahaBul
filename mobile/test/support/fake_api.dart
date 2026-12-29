import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Backend yerine cevap veren `HttpClientAdapter`.
///
/// Cevaplar hazırlandıkları sırayla verilir. Hazırlanmış cevap yokken gelen
/// istek testi düşürür.
class FakeApi extends _Answers implements HttpClientAdapter {
  FakeApi() {
    addTearDown(() => expect(_unexpected, isEmpty, reason: 'Cevabı hazırlanmamış istek'));
  }

  final requests = <FakeRequest>[];
  final _answers = Queue<Future<_Answer>>();
  final _unexpected = <FakeRequest>[];

  /// Sıradaki isteği, dönen nesneye cevap verilene kadar bekletir.
  HeldReply hold() {
    final held = HeldReply._();
    _answers.add(held._answer.future);
    return held;
  }

  @override
  void _add(_Answer answer) => _answers.add(Future.value(answer));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final request = FakeRequest(
      options.method,
      options.path,
      options.data,
      options.headers[HttpHeaders.authorizationHeader] as String?,
    );
    requests.add(request);
    if (_answers.isEmpty) _unexpected.add(request);

    final answer = _answers.isEmpty ? null : await _answers.removeFirst();
    if (answer == null) {
      throw DioException.connectionError(requestOptions: options, reason: 'bağlantı yok');
    }
    return ResponseBody.fromString(
      answer.body == null ? '' : jsonEncode(answer.body),
      answer.status,
      headers: {
        HttpHeaders.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// [FakeApi.hold] ile bekletilen isteğin cevabı.
class HeldReply extends _Answers {
  HeldReply._();

  final _answer = Completer<_Answer>();

  @override
  void _add(_Answer answer) => _answer.complete(answer);
}

class FakeRequest {
  const FakeRequest(this.method, this.path, this.body, this.authorization);

  final String method;
  final String path;
  final Object? body;
  final String? authorization;

  @override
  String toString() => '$method $path';
}

/// Durum kodu ve JSON gövdesi; bağlantı yoksa `null`.
typedef _Answer = ({int status, Object? body})?;

abstract class _Answers {
  void _add(_Answer answer);

  void reply(int status, [Object? body]) => _add((status: status, body: body));

  /// Backend'in hata cevabı; [fields] alan adı → mesaj.
  void error(String code, {int status = 422, Map<String, String> fields = const {}}) =>
      reply(status, {
        'status': status,
        'code': code,
        'fieldErrors': [
          for (final MapEntry(key: field, value: message) in fields.entries)
            {'field': field, 'message': message},
        ],
      });

  void offline() => _add(null);
}
