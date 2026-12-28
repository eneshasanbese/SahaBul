import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/services/api_client.dart';

void main() {
  late HttpServer server;
  late Future<void> Function(HttpRequest request) handler;
  late ApiClient api;
  String? token;
  final expiredTokens = <String>[];

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) => handler(request));
    token = null;
    expiredTokens.clear();
    api = ApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      token: () => token,
      onExpired: expiredTokens.add,
    );
  });
  tearDown(() => server.close(force: true));

  void answer(int status, String body, {String type = 'application/json'}) {
    handler = (request) async {
      request.response
        ..statusCode = status
        ..headers.set(HttpHeaders.contentTypeHeader, type)
        ..add(utf8.encode(body));
      await request.response.close();
    };
  }

  void answerProblem(int status, String body) =>
      answer(status, body, type: 'application/problem+json');

  group('istek', () {
    test('gövde ve Türkçe harfler doğru gider, cevap okunur', () async {
      late String method, contentType, body;
      handler = (request) async {
        method = request.method;
        contentType = request.headers.contentType!.mimeType;
        body = await utf8.decodeStream(request);
        request.response
          ..headers.contentType = ContentType.json
          ..add(utf8.encode('{"name":"Yeşilköy Sahası"}'));
        await request.response.close();
      };

      final result = await api.post('/api/pitches', body: {'name': 'Çağlayan İçi'});

      expect(method, 'POST');
      expect(contentType, 'application/json');
      expect(jsonDecode(body), {'name': 'Çağlayan İçi'});
      expect(result, {'name': 'Yeşilköy Sahası'});
    });

    test('her metot kendi HTTP metoduyla, sorgu adresle gider', () async {
      final requests = <String>[];
      handler = (request) async {
        requests.add('${request.method} ${request.uri}');
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      };

      await api.get('/a', query: {'page': 0, 'size': 20});
      await api.post('/b');
      await api.put('/c');
      await api.patch('/d');
      await api.delete('/e');

      expect(requests, ['GET /a?page=0&size=20', 'POST /b', 'PUT /c', 'PATCH /d', 'DELETE /e']);
    });

    test('Authorization yalnız oturum varken gider', () async {
      final headers = <String?>[];
      handler = (request) async {
        headers.add(request.headers.value(HttpHeaders.authorizationHeader));
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
      };

      await api.get('/a');
      token = 'abc';
      await api.get('/a');
      token = null;
      await api.get('/a');

      expect(headers, [null, 'Bearer abc', null]);
    });

    test('bağlantı 15 saniye, gönderme ve cevap 3 dakika beklenir', () {
      expect(api.options.connectTimeout, const Duration(seconds: 15));
      expect(api.options.sendTimeout, const Duration(minutes: 3));
      expect(api.options.receiveTimeout, const Duration(minutes: 3));
    });
  });

  test('liste cevabı liste, gövdesiz 204 null döner', () async {
    answer(200, '[1,2]');
    expect(await api.get('/a'), [1, 2]);

    handler = (request) async {
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
    };
    expect(await api.delete('/a'), isNull);
  });

  test('409: kod, alan hataları ve ek alan okunur', () async {
    token = 'abc';
    answerProblem(
      409,
      '{"status":409,"code":"CONFLICT","fieldErrors":[{"field":"email","message":"Kayıtlı"}],'
      '"conflicts":[5]}',
    );

    final error = await _errorOf(api.post('/a')) as ApiError;

    expect(error.status, 409);
    expect(error.code, 'CONFLICT');
    expect(error.fieldErrors, {'email': 'Kayıtlı'});
    expect(error.body['conflicts'], [5]);
    expect(expiredTokens, isEmpty);
  });

  test('401: yalnız anahtarla gönderilen istek oturumu düşürür', () async {
    answerProblem(401, '{"code":"UNAUTHENTICATED"}');

    expect(await _errorOf(api.get('/a')), isA<ApiError>());
    expect(expiredTokens, isEmpty);

    token = 'abc';
    expect(await _errorOf(api.get('/a')), isA<ApiError>());
    expect(expiredTokens, ['abc']);
  });

  test('401: istek sürerken oturum değişirse gönderilen anahtar bildirilir', () async {
    token = 'eski';
    handler = (request) async {
      token = 'yeni';
      request.response
        ..statusCode = HttpStatus.unauthorized
        ..headers.contentType = ContentType.json
        ..write('{"code":"UNAUTHENTICATED"}');
      await request.response.close();
    };

    await _errorOf(api.get('/a'));

    expect(expiredTokens, ['eski']);
  });

  group('sunucu hatası', () {
    for (final (name, status, type, body) in [
      ('500', 500, 'application/problem+json', '{"code":"INTERNAL_ERROR"}'),
      ('502 HTML', 502, 'text/html', '<html></html>'),
      ('200 HTML, uyanan backend', 200, 'text/html', '<html></html>'),
      ('bozuk JSON', 200, 'application/json', '{bozuk'),
      ("code'suz 404", 404, 'application/json', '{"status":404}'),
      ('404 HTML', 404, 'text/html', '<html></html>'),
    ]) {
      test(name, () async {
        answer(status, body, type: type);
        expect(await _errorOf(api.get('/a')), isA<ServerError>());
      });
    }

    test('cevap süresinde gelmedi', () async {
      api.options.receiveTimeout = const Duration(milliseconds: 100);
      handler = (request) => Future.delayed(const Duration(milliseconds: 300));
      expect(await _errorOf(api.get('/a')), isA<ServerError>());
    });
  });

  group('bağlantı hatası', () {
    test('sunucu kapalı', () async {
      await server.close(force: true);
      expect(await _errorOf(api.get('/a')), isA<ConnectionError>());
    });

    test('adres çözülemiyor', () async {
      final unknownHost = ApiClient(
        baseUrl: 'http://sahabul.invalid',
        token: () => null,
        onExpired: (_) {},
      );
      expect(await _errorOf(unknownHost.get('/a')), isA<ConnectionError>());
    });

    test('cevap gelirken bağlantı koptu', () async {
      handler = (request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.write(
          'HTTP/1.1 200 OK\r\ncontent-type: application/json\r\ncontent-length: 100\r\n\r\n{"id":',
        );
        await socket.flush();
        socket.destroy();
      };
      expect(await _errorOf(api.get('/a')), isA<ConnectionError>());
    });

    test('cevap başlamadan bağlantı koptu', () async {
      handler = (request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.destroy();
      };
      expect(await _errorOf(api.get('/a')), isA<ConnectionError>());
    });
  });
}

Future<Object> _errorOf(Future<dynamic> request) async {
  try {
    await request;
  } catch (error) {
    return error;
  }
  fail('İstek hata vermedi');
}
