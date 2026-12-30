import '../models/invitation.dart';
import '../services/api_client.dart';
import 'auth_repository.dart';

/// Davet edilen kişinin kodu doğrulaması ve kabulü (FR-67).
class InvitationRepository {
  const InvitationRepository(this._api);

  static const _path = '/api/invitations';

  final ApiClient _api;

  Future<InvitationStep> verify(String email, String code) async => InvitationStep.fromJson(
    await _api.post('$_path/verify', body: {'email': email, 'code': code}),
  );

  /// Çalışan hesabını ve oturumunu açar. Pasif hesapta [phone] `null`'dır.
  Future<OpenedSession> accept(String email, String code, String? phone, String password) async =>
      AuthRepository.readSession(
        await _api.post(
          '$_path/accept',
          body: {'email': email, 'code': code, 'phone': ?phone, 'password': password},
        ),
      );

  /// Oyuncuyu çalışan yapar; backend bütün oturumlarını kapatır.
  Future<void> acceptAsPlayer(String code) =>
      _api.post('$_path/accept-as-player', body: {'code': code});
}
