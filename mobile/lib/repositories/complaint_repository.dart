import '../models/complaint.dart';
import '../services/api_client.dart';

/// Yorumu, cevabı ve ilanı şikâyet etme (FR-62).
class ComplaintRepository {
  const ComplaintRepository(this._api);

  final ApiClient _api;

  /// [id], [type] türündeki içeriğin kimliğidir. Aynı içerik yeniden şikâyet edilirse
  /// ilki kalır.
  Future<void> send(ComplaintType type, int id, ComplaintReason reason, String? description) {
    final path = switch (type) {
      ComplaintType.review => '/api/reviews',
      ComplaintType.reply => '/api/replies',
      ComplaintType.ad => '/api/ads',
    };
    return _api.post(
      '$path/$id/complaints',
      body: {'reason': reason.code, 'description': description},
    );
  }
}
