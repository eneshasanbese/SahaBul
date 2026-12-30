import '../core/errors/app_error.dart';
import '../core/load_provider.dart';
import '../core/view_state.dart';
import '../models/staff.dart';
import '../repositories/staff_repository.dart';

/// Yeni kodun sonucu. [changed], davetin durumu bu sırada değişti ve kod gitmedi
/// demektir.
typedef ResendResult = ({bool changed, AppError? error});

/// Çalışanlar, davetler ve bütün işlemleri (FR-13, FR-14). İşlemin cevabı kadronun son
/// hâlidir; liste yeniden istenmez.
class StaffProvider extends LoadProvider<Staff> {
  StaffProvider(this._staff);

  final StaffRepository _staff;

  /// Ekranda görünen davetler.
  Set<int> get invitationIds => switch (state) {
    DataState(:final data) => {for (final invitation in data.invitations) invitation.id},
    _ => const {},
  };

  @override
  Future<Staff> fetch() => _staff.staff();

  @override
  bool isEmpty(Staff data) => data.employees.isEmpty && data.invitations.isEmpty;

  /// Kodu gönderilemeyen kişi sayısını döndürür.
  Future<int> invite(NewInvitation invitation) async {
    final staff = await _staff.invite(invitation);
    setData(staff);
    return staff.invitations.firstOrNull?.unsentCount ?? 0;
  }

  /// Listeyi yeniler; [invitation], [knownIds]'te olmayan bir davet olarak kayıtlı mı.
  Future<bool> isSaved(NewInvitation invitation, Set<int> knownIds) async {
    final staff = await fetch();
    setData(staff);
    return staff.invitations.any(
      (saved) => !knownIds.contains(saved.id) && invitation.matches(saved),
    );
  }

  Future<ResendResult> resend(int recipientId) async {
    try {
      return (changed: await _change(() => _staff.resend(recipientId)), error: null);
    } on AppError catch (error) {
      return (changed: false, error: error);
    }
  }

  /// Davetin durumu bu sırada değiştiyse iptal etmeden `true` döndürür.
  Future<bool> cancel(int recipientId) => _change(() => _staff.cancel(recipientId));

  Future<void> removeEmployee(int id) async => setData(await _staff.removeEmployee(id));

  /// Dönen kadroyu yazar. Davetin durumu değiştiyse listenin son hâlini okuyup yazar ve
  /// `true` döndürür.
  Future<bool> _change(Future<Staff> Function() request) async {
    var changed = false;
    Staff staff;
    try {
      staff = await request();
    } on ApiError catch (error) {
      if (!error.hasCode('INVITATION_CHANGED')) rethrow;
      changed = true;
      staff = await fetch();
    }
    setData(staff);
    return changed;
  }
}
