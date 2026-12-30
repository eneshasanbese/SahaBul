import '../core/errors/app_error.dart';
import 'business.dart';
import 'json_time.dart';
import 'pitch_status.dart';

/// İşletme penceresinin bilgileri; backend'in `BusinessDetailResponse` cevabı.
class BusinessDetail {
  const BusinessDetail({
    required this.status,
    required this.ownerName,
    required this.ownerEmail,
    required this.phone,
    required this.districtName,
    required this.provinceName,
    required this.address,
    required this.taxNumber,
    required this.rejectionReason,
    required this.changedAt,
    required this.pitches,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BusinessDetail.fromJson(dynamic json) {
    if (json case {
      'status': final String code,
      'ownerName': final String ownerName,
      'ownerEmail': final String ownerEmail,
      'phone': final String phone,
      'districtName': final String districtName,
      'provinceName': final String provinceName,
      'address': final String address,
      'taxNumber': final String taxNumber,
      'rejectionReason': final String? rejectionReason,
      'submittedAt': final String submittedAt,
      'decidedAt': final String? decidedAt,
      'pitches': final List<dynamic> pitches,
    }) {
      final status = BusinessStatus.byCode[code];
      final changedAt = status == BusinessStatus.pending ? submittedAt : decidedAt;
      if (status != null && changedAt != null) {
        return BusinessDetail(
          status: status,
          ownerName: ownerName,
          ownerEmail: ownerEmail,
          phone: phone,
          districtName: districtName,
          provinceName: provinceName,
          address: address,
          taxNumber: taxNumber,
          rejectionReason: rejectionReason,
          changedAt: readTime(changedAt),
          pitches: [for (final pitch in pitches) BusinessPitch.fromJson(pitch)],
        );
      }
    }
    throw const ServerError();
  }

  final BusinessStatus status;
  final String ownerName;
  final String ownerEmail;
  final String phone;
  final String districtName;
  final String provinceName;
  final String address;
  final String taxNumber;
  final String? rejectionReason;

  /// [status]'a geçtiği zaman: bekleyende gönderilme, diğerlerinde karar.
  final DateTime changedAt;

  /// Ekleniş sırasıyla.
  final List<BusinessPitch> pitches;
}

/// İşletme penceresindeki saha.
class BusinessPitch {
  const BusinessPitch(this.name, this.status);

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BusinessPitch.fromJson(dynamic json) {
    if (json case {'name': final String name, 'status': final String code}) {
      if (PitchStatus.byCode[code] case final status?) return BusinessPitch(name, status);
    }
    throw const ServerError();
  }

  final String name;
  final PitchStatus status;
}
