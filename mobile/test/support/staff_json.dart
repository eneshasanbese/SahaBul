/// Backend'in `StaffResponse` cevabı.
Map<String, dynamic> staffJson({
  List<Map<String, dynamic>> employees = const [],
  List<Map<String, dynamic>> invitations = const [],
}) => {'employees': employees, 'invitations': invitations};

Map<String, dynamic> employeeJson(
  int id, {
  String name = 'Ahmet Demir',
  String email = 'ahmet@example.com',
  String startedAt = '2026-09-10T08:00:00Z',
}) => {'id': id, 'fullName': name, 'email': email, 'startedAt': startedAt};

/// Bir çalışan arayan, iki kişiye giden açık davet; [changes] alanları değiştirir.
Map<String, dynamic> invitationJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'wantedCount': 1,
  'acceptedCount': 0,
  'status': 'OPEN',
  'expiresAt': '2026-12-29T11:31:00Z',
  'recipients': [selinJson(), canJson()],
  ...changes,
};

Map<String, dynamic> recipientJson(int id, String name, String email, String status) => {
  'id': id,
  'fullName': name,
  'email': email,
  'status': status,
};

Map<String, dynamic> selinJson([String status = 'WAITING']) =>
    recipientJson(11, 'Selin Ak', 'selin@example.com', status);

Map<String, dynamic> canJson([String status = 'WAITING']) =>
    recipientJson(12, 'Can Su', 'can@example.com', status);
