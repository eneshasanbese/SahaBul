import 'app_error.dart';

/// Hatanın şeritte ve pencerede yazan kısa hâli (docs/05, Ortak durumlar).
///
/// Ekranın tanımadığı [ApiError] sunucu hatası gibi yazılır.
extension AppErrorText on AppError {
  String get shortText => this is ConnectionError ? 'Bağlantı kurulamadı.' : 'Bir sorun oluştu.';

  /// Pencerede ana düğmenin üstünde duran yazı.
  String get retryText => '$shortText Yeniden dene.';
}
