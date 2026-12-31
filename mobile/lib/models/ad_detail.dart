import '../core/errors/app_error.dart';
import 'ad.dart';
import 'json_time.dart';

/// Tek ilan; backend'in `AdDetailResponse` cevabı.
class AdDetail {
  const AdDetail({
    required this.own,
    required this.ownerName,
    required this.status,
    required this.closeReason,
    required this.businessName,
    required this.pitchName,
    required this.districtName,
    required this.provinceName,
    required this.startsAt,
    required this.note,
    required this.positions,
    required this.lastHour,
    required this.started,
    required this.ended,
    required this.myRequest,
    required this.requests,
    required this.participants,
    required this.totalRequestCount,
    required this.complainable,
    required this.complained,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory AdDetail.fromJson(dynamic json) {
    if (json
        case {
          'own': final bool own,
          'ownerName': final String ownerName,
          'status': final String status,
          'closeReason': final String? closeReason,
          'businessName': final String businessName,
          'pitchName': final String pitchName,
          'districtName': final String districtName,
          'provinceName': final String provinceName,
          'startsAt': final String startsAt,
          'note': final String? note,
          'positions': final List<dynamic> positions,
          'lastHour': final bool lastHour,
          'started': final bool started,
          'ended': final bool ended,
          'myRequest': final Object? myRequest,
          'requests': final List<dynamic>? requests,
          'participants': final List<dynamic>? participants,
          'totalRequestCount': final int? totalRequestCount,
          'complainable': final bool complainable,
          'complained': final bool complained,
        }
        when !own || (requests != null && participants != null && totalRequestCount != null)) {
      final ad = AdDetail(
        own: own,
        ownerName: ownerName,
        status: AdStatus.fromCode(status),
        closeReason: closeReason == null ? null : AdCloseReason.fromCode(closeReason),
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        provinceName: provinceName,
        startsAt: readTime(startsAt),
        note: note,
        positions: [for (final position in positions) AdPosition.fromJson(position)],
        lastHour: lastHour,
        started: started,
        ended: ended,
        myRequest: myRequest == null ? null : MyRequest.fromJson(myRequest),
        requests: [for (final request in requests ?? const []) AdRequest.fromJson(request)],
        participants: [
          for (final participant in participants ?? const []) AdParticipant.fromJson(participant),
        ],
        totalRequestCount: totalRequestCount ?? 0,
        complainable: complainable,
        complained: complained,
      );
      if (ad._rowsKnown) return ad;
    }
    throw const ServerError();
  }

  /// İlan bu kişinin; ilan sahibinin görünümü çizilir.
  final bool own;
  final String ownerName;

  /// Süresi geçen ilanı da backend kapalı gönderir; telefonun saatine bakılmaz.
  final AdStatus status;

  /// Yalnız ilan sahibinde doludur. Kapalı ilanda `null` ise maça 30 dakikadan az kalmıştır.
  final AdCloseReason? closeReason;
  final String businessName;
  final String pitchName;
  final String districtName;
  final String provinceName;
  final DateTime startsAt;
  final String? note;
  final List<AdPosition> positions;

  /// Maça 1 saatten az kaldı; maç başlayınca da `true` kalır (FR-54).
  final bool lastHour;
  final bool started;
  final bool ended;

  /// Bu kişinin bu ilana gönderdiği istek.
  final MyRequest? myRequest;

  /// Cevap bekleyen istekler, geliş sırasıyla; yalnız ilan sahibinde doludur.
  final List<AdRequest> requests;

  /// Kabul edilmiş oyuncular; yalnız ilan sahibinde doludur.
  final List<AdParticipant> participants;

  /// İlana gelmiş bütün istekler, sonuçlananlar dahil.
  final int totalRequestCount;

  /// Kişi bu ilanı şu an şikâyet edebilir (FR-62).
  final bool complainable;

  /// Kişi bu ilanı şikâyet etti.
  final bool complained;

  AdPosition positionOf(int id) => positions.firstWhere((position) => position.id == id);

  /// İsteklerin ve katılanların satırları bu ilanda var.
  bool get _rowsKnown {
    final ids = {for (final position in positions) position.id};
    return ids.containsAll([
      ?myRequest?.positionId,
      for (final request in requests) request.positionId,
      for (final participant in participants) participant.positionId,
    ]);
  }

  /// [positionId] satırı dolmuş hâli.
  AdDetail withFilled(int positionId) => _copyWith(
    positions: [
      for (final position in positions) position.id == positionId ? position.filled() : position,
    ],
  );

  /// Kişinin şikâyet ettiği hâli.
  AdDetail withComplaint() => _copyWith(complainable: false, complained: true);

  AdDetail _copyWith({List<AdPosition>? positions, bool? complainable, bool? complained}) =>
      AdDetail(
        own: own,
        ownerName: ownerName,
        status: status,
        closeReason: closeReason,
        businessName: businessName,
        pitchName: pitchName,
        districtName: districtName,
        provinceName: provinceName,
        startsAt: startsAt,
        note: note,
        positions: positions ?? this.positions,
        lastHour: lastHour,
        started: started,
        ended: ended,
        myRequest: myRequest,
        requests: requests,
        participants: participants,
        totalRequestCount: totalRequestCount,
        complainable: complainable ?? this.complainable,
        complained: complained ?? this.complained,
      );
}

/// İlanın neden kapandığı (FR-55, FR-71).
enum AdCloseReason {
  owner('OWNER'),
  bookingCancelled('BOOKING_CANCELLED'),
  removed('REMOVED'),
  suspended('SUSPENDED');

  const AdCloseReason(this.code);

  /// Backend'deki adı.
  final String code;

  /// Tanınmayan adda [ServerError] fırlatır.
  static AdCloseReason fromCode(String code) =>
      values.firstWhere((reason) => reason.code == code, orElse: () => throw const ServerError());
}

/// Kişinin ilana gönderdiği istek.
class MyRequest {
  const MyRequest({
    required this.id,
    required this.positionId,
    required this.status,
    required this.createdAt,
    required this.matchCancelled,
    required this.ownerPhone,
  });

  factory MyRequest.fromJson(Object json) => switch (json) {
    {
      'id': final int id,
      'positionId': final int positionId,
      'status': final String status,
      'createdAt': final String createdAt,
      'matchCancelled': final bool matchCancelled,
      'ownerPhone': final String? ownerPhone,
    } =>
      MyRequest(
        id: id,
        positionId: positionId,
        status: JoinRequestStatus.fromCode(status),
        createdAt: readTime(createdAt),
        matchCancelled: matchCancelled,
        ownerPhone: ownerPhone,
      ),
    _ => throw const ServerError(),
  };

  final int id;
  final int positionId;
  final JoinRequestStatus status;
  final DateTime createdAt;

  /// Rezervasyon iptal edildi; kabul edilmiş istek kabul edilmiş kalır.
  final bool matchCancelled;

  /// Yalnız istek kabul edilmişken doludur (FR-53).
  final String? ownerPhone;
}

/// İlan sahibinin cevap bekleyen isteği; oyuncunun telefonunu taşımaz.
class AdRequest {
  const AdRequest({required this.id, required this.positionId, required this.playerName});

  factory AdRequest.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'positionId': final int positionId,
      'playerName': final String playerName,
    } =>
      AdRequest(id: id, positionId: positionId, playerName: playerName),
    _ => throw const ServerError(),
  };

  final int id;
  final int positionId;
  final String playerName;
}

/// İlan sahibinin kabul ettiği oyuncu (FR-53).
class AdParticipant {
  const AdParticipant({
    required this.requestId,
    required this.positionId,
    required this.playerName,
    required this.phone,
  });

  factory AdParticipant.fromJson(dynamic json) => switch (json) {
    {
      'id': final int id,
      'positionId': final int positionId,
      'playerName': final String playerName,
      'phone': final String phone,
    } =>
      AdParticipant(requestId: id, positionId: positionId, playerName: playerName, phone: phone),
    _ => throw const ServerError(),
  };

  /// Kabul edilen isteğin kimliği; oyuncu bununla çıkarılır.
  final int requestId;
  final int positionId;
  final String playerName;
  final String phone;
}
