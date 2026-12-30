/// Backend çağrısının ekranlara çıkan hataları.
sealed class AppError implements Exception {
  const AppError();

  /// Backend'in hata kodu [code] mu.
  bool hasCode(String code) => false;

  /// Kayıt yok veya bu kişiye görünmüyor.
  bool get notFound => hasCode('NOT_FOUND');

  /// Çalışanın işletmesinin sahibi askıda (FR-70).
  bool get ownerSuspended => hasCode('OWNER_SUSPENDED');
}

/// Bağlantı kurulamadı veya yarıda koptu.
class ConnectionError extends AppError {
  const ConnectionError();
}

/// Backend hata verdi, süre doldu veya cevap okunamadı.
class ServerError extends AppError {
  const ServerError();
}

/// Backend isteği, nedenini [code] ile söyleyerek reddetti.
class ApiError extends AppError {
  const ApiError({
    required this.status,
    required this.code,
    this.fieldErrors = const {},
    this.body = const {},
  });

  final int status;
  final String code;

  /// Alan adı → alanın altında gösterilecek mesaj.
  final Map<String, String> fieldErrors;

  /// Cevabın tamamı; hatanın kendi alanları (ör. çakışan rezervasyonlar) buradan okunur.
  final Map<String, dynamic> body;

  @override
  bool hasCode(String code) => code == this.code;
}
