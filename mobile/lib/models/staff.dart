import '../core/errors/app_error.dart';
import '../core/field_rules.dart';
import 'json_time.dart';

/// İşletmenin çalışanları ve davetleri; backend'in `StaffResponse` cevabı.
class Staff {
  const Staff({required this.employees, required this.invitations});

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory Staff.fromJson(dynamic json) => switch (json) {
    {'employees': final List<dynamic> employees, 'invitations': final List<dynamic> invitations} =>
      Staff(
        employees: [for (final employee in employees) Employee.fromJson(employee)],
        invitations: [for (final invitation in invitations) StaffInvitation.fromJson(invitation)],
      ),
    _ => throw const ServerError(),
  };

  /// Süren çalışanlar, işe giriş sırasıyla.
  final List<Employee> employees;

  /// Yeniden eskiye.
  final List<StaffInvitation> invitations;
}

class Employee {
  const Employee({
    required this.id,
    required this.fullName,
    required this.email,
    required this.startedAt,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory Employee.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'fullName': final String fullName,
      'email': final String email,
      'startedAt': final String startedAt,
    } =>
      Employee(id: id, fullName: fullName, email: email, startedAt: readTime(startedAt)),
    _ => throw const ServerError(),
  };

  final int id;
  final String fullName;
  final String email;
  final DateTime startedAt;
}

/// Davetin durumu (FR-13, FR-66).
enum InvitationStatus {
  open('OPEN'),
  full('FULL'),
  expired('EXPIRED');

  const InvitationStatus(this.code);

  /// Backend'deki adı.
  final String code;

  static InvitationStatus fromCode(String code) =>
      values.firstWhere((status) => status.code == code, orElse: () => throw const ServerError());
}

/// Birden çok kişiye giden davet.
class StaffInvitation {
  const StaffInvitation({
    required this.id,
    required this.wantedCount,
    required this.acceptedCount,
    required this.status,
    required this.expiresAt,
    required this.recipients,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory StaffInvitation.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'wantedCount': final int wantedCount,
      'acceptedCount': final int acceptedCount,
      'status': final String status,
      'expiresAt': final String expiresAt,
      'recipients': final List<dynamic> recipients,
    } =>
      StaffInvitation(
        id: id,
        wantedCount: wantedCount,
        acceptedCount: acceptedCount,
        status: InvitationStatus.fromCode(status),
        expiresAt: readTime(expiresAt),
        recipients: [for (final recipient in recipients) InvitationRecipient.fromJson(recipient)],
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final int wantedCount;
  final int acceptedCount;
  final InvitationStatus status;
  final DateTime expiresAt;
  final List<InvitationRecipient> recipients;

  /// Kodu gönderilemeyen kişi sayısı.
  int get unsentCount =>
      recipients.where((recipient) => recipient.status == RecipientStatus.notSent).length;
}

/// Davet edilen kişinin durumu.
enum RecipientStatus {
  waiting('WAITING'),
  notSent('NOT_SENT'),
  locked('LOCKED'),
  accepted('ACCEPTED'),
  cancelled('CANCELLED'),
  expired('EXPIRED'),
  full('FULL');

  const RecipientStatus(this.code);

  /// Backend'deki adı.
  final String code;

  /// Yeni kod gönderilebilir, daveti iptal edilebilir.
  bool get pending => this == waiting || this == notSent || this == locked;

  static RecipientStatus fromCode(String code) =>
      values.firstWhere((status) => status.code == code, orElse: () => throw const ServerError());
}

class InvitationRecipient {
  const InvitationRecipient({
    required this.id,
    required this.fullName,
    required this.email,
    required this.status,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory InvitationRecipient.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'fullName': final String fullName,
      'email': final String email,
      'status': final String status,
    } =>
      InvitationRecipient(
        id: id,
        fullName: fullName,
        email: email,
        status: RecipientStatus.fromCode(status),
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final String fullName;
  final String email;
  final RecipientStatus status;
}

typedef InvitedPerson = ({String fullName, String email});

/// Gönderilecek davet (FR-13).
class NewInvitation {
  const NewInvitation(this.wantedCount, this.people);

  final int wantedCount;
  final List<InvitedPerson> people;

  Map<String, dynamic> toJson() => {
    'wantedCount': wantedCount,
    'people': [
      for (final person in people) {'fullName': person.fullName, 'email': person.email},
    ],
  };

  /// [invitation] aynı sayıda çalışan arıyor ve aynı kişilere gitmiş.
  bool matches(StaffInvitation invitation) {
    final invited = {for (final person in people) FieldRules.emailKey(person.email)};
    final recipients = {
      for (final recipient in invitation.recipients) FieldRules.emailKey(recipient.email),
    };
    return invitation.wantedCount == wantedCount &&
        recipients.length == invited.length &&
        recipients.containsAll(invited);
  }
}
