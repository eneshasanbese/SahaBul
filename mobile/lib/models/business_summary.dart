import '../core/errors/app_error.dart';
import 'json_time.dart';

/// Yöneticinin listesindeki işletme; backend'in `BusinessSummaryResponse` cevabı.
class BusinessSummary {
  const BusinessSummary({
    required this.id,
    required this.name,
    required this.districtName,
    required this.provinceName,
    required this.ownerName,
    required this.ownerSuspended,
    required this.pitchCount,
    required this.submittedAt,
    required this.decidedAt,
  });

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory BusinessSummary.fromJson(dynamic json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'districtName': final String districtName,
      'provinceName': final String provinceName,
      'ownerName': final String ownerName,
      'ownerSuspended': final bool ownerSuspended,
      'pitchCount': final int pitchCount,
      'submittedAt': final String submittedAt,
      'decidedAt': final String? decidedAt,
    }) {
      return BusinessSummary(
        id: id,
        name: name,
        districtName: districtName,
        provinceName: provinceName,
        ownerName: ownerName,
        ownerSuspended: ownerSuspended,
        pitchCount: pitchCount,
        submittedAt: readTime(submittedAt),
        decidedAt: decidedAt == null ? null : readTime(decidedAt),
      );
    }
    throw const ServerError();
  }

  final int id;
  final String name;
  final String districtName;
  final String provinceName;
  final String ownerName;
  final bool ownerSuspended;
  final int pitchCount;
  final DateTime submittedAt;

  /// Karar zamanı; bekleyen başvuruda `null`.
  final DateTime? decidedAt;
}
