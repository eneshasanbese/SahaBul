import 'package:flutter_test/flutter_test.dart';
import 'package:sahabul/core/errors/app_error.dart';
import 'package:sahabul/models/invitation.dart';
import 'package:sahabul/models/staff.dart';

import '../support/invitation_screen.dart';
import '../support/staff_json.dart';

void main() {
  final serverError = throwsA(isA<ServerError>());

  test('kadro, davetler ve kişiler okunur', () {
    final staff = Staff.fromJson(
      staffJson(employees: [employeeJson(3)], invitations: [invitationJson(7)]),
    );
    final employee = staff.employees.single;
    expect(
      (employee.id, employee.fullName, employee.email, employee.startedAt),
      (3, 'Ahmet Demir', 'ahmet@example.com', DateTime.utc(2026, 9, 10, 8)),
    );
    final invitation = staff.invitations.single;
    expect(
      (invitation.id, invitation.wantedCount, invitation.acceptedCount, invitation.status),
      (7, 1, 0, InvitationStatus.open),
    );
    expect(invitation.expiresAt, DateTime.utc(2026, 12, 29, 11, 31));
    expect([for (final person in invitation.recipients) person.id], [11, 12]);
  });

  test('tanınmayan enum değeri ve eksik alan sunucu hatasıdır', () {
    for (final json in [
      staffJson(
        invitations: [
          invitationJson(7, {'status': 'NEW'}),
        ],
      ),
      staffJson(
        invitations: [
          invitationJson(7, {
            'recipients': [selinJson('NEW')],
          }),
        ],
      ),
      staffJson(employees: [employeeJson(3)..remove('email')]),
      {'employees': <dynamic>[]},
      null,
    ]) {
      expect(() => Staff.fromJson(json), serverError, reason: '$json');
    }
    expect(() => InvitationStep.fromJson({'nextStep': 'NEW'}), serverError);
    expect(() => InvitationStep.fromJson(null), serverError);
  });

  test('engeller hata gövdesinden okunur; okunamayan engel sunucu hatasıdır', () {
    ApiError error(Map<String, dynamic> body) =>
        ApiError(status: 409, code: 'INVITATION_BLOCKED', body: body);

    final blockers = InvitationBlocker.listOf(
      error(blockedJson([blockerJson('AD'), blockerJson('HOLD')])),
    );
    expect([for (final blocker in blockers) blocker.type], [BlockerType.ad, BlockerType.hold]);
    expect(blockers.first.startsAt, DateTime.utc(2026, 12, 26, 18));

    expect(() => InvitationBlocker.listOf(error(const {})), serverError);
    expect(() => InvitationBlocker.listOf(error(blockedJson([blockerJson('NEW')]))), serverError);
  });

  test('FR-13: aynı davet, aranan sayı ve e-postalarla tanınır', () {
    NewInvitation invitation(int count, List<String> emails) => NewInvitation(count, [
      for (final email in emails) (fullName: 'Örnek Çalışan', email: email),
    ]);
    final saved = StaffInvitation.fromJson(invitationJson(7));

    expect(invitation(1, ['CAN@example.com', 'selin@example.com']).matches(saved), isTrue);
    expect(invitation(2, ['can@example.com', 'selin@example.com']).matches(saved), isFalse);
    expect(invitation(1, ['can@example.com']).matches(saved), isFalse);
    expect(invitation(1, ['can@example.com', 'baska@example.com']).matches(saved), isFalse);
    expect(
      invitation(1, ['can@example.com', 'selin@example.com', 'x@example.com']).matches(saved),
      isFalse,
    );
  });
}
