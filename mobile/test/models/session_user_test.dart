import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/core/routing/app_routes.dart';
import 'package:sahabul/models/session_user.dart';

import '../support/test_app.dart';

void main() {
  test('fromJson beş alanı okur; yöneticinin telefonu yoktur', () {
    final owner = SessionUser.fromJson(accountJson(Visitor.owner));
    expect(owner.fullName, 'Örnek Sahip');
    expect(owner.email, 'owner@example.com');
    expect(owner.phone, '+905550000001');
    expect(owner.role, UserRole.owner);
    expect(owner.businessApproved, isTrue);

    expect(SessionUser.fromJson(accountJson(Visitor.admin)).phone, isNull);
  });

  test('beklenmeyen veri sunucu hatasıdır', () {
    final account = accountJson(Visitor.player);
    for (final json in [
      null,
      <dynamic>[],
      <String, dynamic>{},
      {...account, 'role': 'GUEST'},
      {...account, 'fullName': null},
      {...account, 'phone': 5},
      {...account, 'businessApproved': 'true'},
    ]) {
      expect(() => SessionUser.fromJson(json), throwsA(isA<ServerError>()), reason: '$json');
    }
  });

  test('eşitlik bütün alanlara bakar', () {
    final account = accountJson(Visitor.player);
    final user = SessionUser.fromJson(account);
    expect(user, SessionUser.fromJson({...account}));
    expect(user.hashCode, SessionUser.fromJson({...account}).hashCode);

    for (final change in [
      {'fullName': 'Başka Ad'},
      {'email': 'baska@example.com'},
      {'phone': '+905550000002'},
      {'role': 'EMPLOYEE'},
      {'businessApproved': true},
    ]) {
      expect(user, isNot(SessionUser.fromJson({...account, ...change})), reason: '$change');
    }
  });

  test('onaylanan sahibin yalnız onayı değişir', () {
    final pending = SessionUser.fromJson(accountJson(Visitor.pendingOwner));
    final approved = {...accountJson(Visitor.pendingOwner), 'businessApproved': true};
    expect(pending.approved(), SessionUser.fromJson(approved));
  });

  test('rolün Türkçe adı docs/06 ile aynıdır', () {
    expect(
      [for (final role in UserRole.values) role.label],
      ['Oyuncu', 'İşletme sahibi', 'Çalışan', 'Sistem yöneticisi'],
    );
  });
}
