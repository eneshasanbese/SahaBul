import 'package:flutter/foundation.dart';

import '../core/paged_provider.dart';
import '../models/complaint.dart';
import '../models/page_result.dart';
import '../repositories/complaint_admin_repository.dart';

/// Şikâyetler'in bir sekmesi: durumu [status] olan şikâyetler.
class ComplaintListProvider extends PagedProvider<ComplaintSummary> {
  ComplaintListProvider(this._complaints, this.status);

  final ComplaintAdminRepository _complaints;
  final ComplaintStatus status;
  ComplaintType? _type;

  @override
  Future<PageResult<ComplaintSummary>> fetchPage(int page) => _complaints.list(status, _type, page);

  @override
  Object idOf(ComplaintSummary item) => item.id;

  /// Liste başka türle yüklenmişse baştan yükler, yoksa ekrandaki liste dururken yeniler.
  void show(ComplaintType? type) {
    if (type == _type) {
      refresh();
    } else {
      _type = type;
      load();
    }
  }
}

/// Şikâyetler'in sekmeleri ve iki sekmenin ortak tür filtresi (FR-63).
class ComplaintsProvider extends ChangeNotifier {
  ComplaintsProvider(ComplaintAdminRepository complaints)
    : _pending = ComplaintListProvider(complaints, ComplaintStatus.pending),
      _resolved = ComplaintListProvider(complaints, ComplaintStatus.resolved);

  final ComplaintListProvider _pending;
  final ComplaintListProvider _resolved;
  late ComplaintListProvider _selected = _pending;
  ComplaintType? _type;

  /// Açık sekmenin listesi.
  ComplaintListProvider get selected => _selected;

  /// Seçili tür; filtre yoksa `null`.
  ComplaintType? get type => _type;

  void select(ComplaintStatus status) {
    _selected = switch (status) {
      ComplaintStatus.pending => _pending,
      ComplaintStatus.resolved => _resolved,
    };
    _show();
  }

  /// Kapalı sekme yeni filtreyle ancak seçilince yüklenir.
  void filter(ComplaintType? type) {
    if (type == _type) return;
    _type = type;
    _show();
  }

  void _show() {
    _selected.show(_type);
    notifyListeners();
  }

  Future<void> refresh() => _selected.refresh();

  /// Sonuçlanan şikâyetleri bekleyenlerden hemen çıkarır.
  Future<void> removePending(Set<int> ids) => _pending.removeAll(ids);

  @override
  void dispose() {
    _pending.dispose();
    _resolved.dispose();
    super.dispose();
  }
}
