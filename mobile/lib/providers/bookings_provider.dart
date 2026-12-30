import '../core/paged_provider.dart';
import '../models/booking_summary.dart';
import '../models/page_result.dart';
import '../repositories/booking_repository.dart';

/// Rezervasyonlarım'ın bir sekmesi (FR-31).
class BookingsProvider extends PagedProvider<BookingSummary> {
  BookingsProvider(this._bookings, this.tab);

  final BookingRepository _bookings;
  final BookingTab tab;

  @override
  Future<PageResult<BookingSummary>> fetchPage(int page) => _bookings.list(tab, page);

  @override
  Object idOf(BookingSummary item) => item.id;
}
