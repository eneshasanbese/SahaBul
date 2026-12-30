import '../core/load_provider.dart';
import '../models/business_detail.dart';
import '../repositories/business_admin_repository.dart';

/// İşletme penceresinin bilgileri.
class BusinessDetailProvider extends LoadProvider<BusinessDetail> {
  BusinessDetailProvider(this._businesses, this._id);

  final BusinessAdminRepository _businesses;
  final int _id;

  @override
  Future<BusinessDetail> fetch() => _businesses.detail(_id);
}
