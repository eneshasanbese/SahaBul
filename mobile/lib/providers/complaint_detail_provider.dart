import '../core/load_provider.dart';
import '../models/complaint.dart';
import '../repositories/complaint_admin_repository.dart';

/// Açılan şikâyetin bilgileri.
class ComplaintDetailProvider extends LoadProvider<ComplaintDetail> {
  ComplaintDetailProvider(this._complaints, this._id);

  final ComplaintAdminRepository _complaints;
  final int _id;

  @override
  Future<ComplaintDetail> fetch() => _complaints.detail(_id);
}
