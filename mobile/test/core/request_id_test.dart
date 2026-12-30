import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/request_id.dart';

void main() {
  test('FR-35: 2000 kimlik sürüm 4 UUID biçimindedir ve hepsi farklıdır', () {
    final ids = {for (var i = 0; i < 2000; i++) RequestId.create()};
    expect(ids, hasLength(2000));
    final format = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    expect(ids.where((id) => !format.hasMatch(id)), isEmpty);
    expect(ids.map((id) => id[19]).toSet(), {'8', '9', 'a', 'b'});
  });
}
