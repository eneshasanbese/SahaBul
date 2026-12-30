import '../core/errors/app_error.dart';
import 'json_time.dart';

/// İlanda aranan oyuncunun mevkisi (FR-48).
enum PlayerPosition {
  goalkeeper('GOALKEEPER', 'Kaleci'),
  defender('DEFENDER', 'Defans'),
  midfielder('MIDFIELDER', 'Orta saha'),
  forward('FORWARD', 'Forvet'),
  any('ANY', 'Fark etmez');

  const PlayerPosition(this.code, this.label);

  /// Backend'deki adı.
  final String code;
  final String label;

  static PlayerPosition fromCode(String code) => _byCode(values, (value) => value.code, code);
}

/// İlanda aranan oyuncunun seviyesi (FR-48).
enum PlayerLevel {
  beginner('BEGINNER', 'Başlangıç'),
  intermediate('INTERMEDIATE', 'Orta'),
  advanced('ADVANCED', 'İyi');

  const PlayerLevel(this.code, this.label);

  /// Backend'deki adı.
  final String code;
  final String label;

  static PlayerLevel fromCode(String code) => _byCode(values, (value) => value.code, code);
}

/// İlanın durumu (FR-55).
enum AdStatus {
  open('OPEN'),
  full('FULL'),
  closed('CLOSED');

  const AdStatus(this.code);

  /// Backend'deki adı.
  final String code;

  static AdStatus fromCode(String code) => _byCode(values, (value) => value.code, code);
}

/// Katılma isteğinin durumu.
enum JoinRequestStatus {
  pending('PENDING'),
  accepted('ACCEPTED'),
  rejected('REJECTED'),
  removed('REMOVED'),
  withdrawn('WITHDRAWN'),
  left('LEFT'),
  dropped('DROPPED');

  const JoinRequestStatus(this.code);

  /// Backend'deki adı.
  final String code;

  static JoinRequestStatus fromCode(String code) => _byCode(values, (value) => value.code, code);
}

/// Tanınmayan adda [ServerError] fırlatır.
T _byCode<T>(List<T> values, String Function(T value) codeOf, String code) =>
    values.firstWhere((value) => codeOf(value) == code, orElse: () => throw const ServerError());

/// İlanda aranan oyuncu satırı.
class AdPosition {
  const AdPosition({
    required this.id,
    required this.position,
    required this.level,
    required this.neededCount,
    required this.openCount,
    required this.feePerPerson,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory AdPosition.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'position': final String position,
      'level': final String level,
      'neededCount': final int neededCount,
      'openCount': final int openCount,
      'feePerPerson': final num feePerPerson,
    } =>
      AdPosition(
        id: id,
        position: PlayerPosition.fromCode(position),
        level: PlayerLevel.fromCode(level),
        neededCount: neededCount,
        openCount: openCount,
        feePerPerson: feePerPerson,
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final PlayerPosition position;
  final PlayerLevel level;
  final int neededCount;

  /// Kalan yer.
  final int openCount;

  /// Yalnız bilgidir, uygulama tahsil etmez (FR-49).
  final num feePerPerson;

  bool get full => openCount == 0;

  /// "Forvet · İyi".
  String get label => '${position.label} · ${level.label}';

  /// Bütün yerleri dolmuş hâli.
  AdPosition filled() => AdPosition(
    id: id,
    position: position,
    level: level,
    neededCount: neededCount,
    openCount: 0,
    feePerPerson: feePerPerson,
  );
}

/// Listedeki ilan; backend'in `AdCardResponse` cevabı.
class AdSummary {
  const AdSummary({
    required this.id,
    required this.status,
    required this.businessName,
    required this.pitchName,
    required this.districtName,
    required this.startsAt,
    required this.pendingRequestCount,
    required this.positions,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory AdSummary.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'status': final String status,
      'businessName': final String businessName,
      'pitchName': final String pitchName,
      'districtName': final String districtName,
      'startsAt': final String startsAt,
      'pendingRequestCount': final int? pendingRequestCount,
      'positions': final List<dynamic> positions,
    } =>
      AdSummary(
        id: id,
        status: AdStatus.fromCode(status),
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        startsAt: readTime(startsAt),
        pendingRequestCount: pendingRequestCount,
        positions: [for (final position in positions) AdPosition.fromJson(position)],
      ),
    _ => throw const ServerError(),
  };

  final int id;

  /// Süresi geçen ilanı da backend kapalı gönderir; telefonun saatine bakılmaz.
  final AdStatus status;
  final String businessName;
  final String pitchName;
  final String districtName;
  final DateTime startsAt;

  /// Cevap bekleyen istek sayısı; başkasının ilanında `null`.
  final int? pendingRequestCount;
  final List<AdPosition> positions;
}

/// Açılacak ilanın bir satırı.
typedef NewAdPosition = ({
  PlayerPosition position,
  PlayerLevel level,
  int neededCount,
  num feePerPerson,
});
