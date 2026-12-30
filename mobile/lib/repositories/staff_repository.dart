import '../models/staff.dart';
import '../services/api_client.dart';

/// Sahibin çalışanları ve davetleri. Her işlem kadronun son hâlini döndürür.
class StaffRepository {
  const StaffRepository(this._api);

  static const _recipients = '/api/business/invitation-recipients';

  final ApiClient _api;

  Future<Staff> staff() async => Staff.fromJson(await _api.get('/api/business/staff'));

  Future<Staff> invite(NewInvitation invitation) async =>
      Staff.fromJson(await _api.post('/api/business/invitations', body: invitation.toJson()));

  /// Kişiye yeni kod gönderir; eskisi geçersiz olur.
  Future<Staff> resend(int recipientId) async =>
      Staff.fromJson(await _api.post('$_recipients/$recipientId/resend'));

  Future<Staff> cancel(int recipientId) async =>
      Staff.fromJson(await _api.post('$_recipients/$recipientId/cancel'));

  Future<Staff> removeEmployee(int id) async =>
      Staff.fromJson(await _api.post('/api/business/employees/$id/remove'));
}
