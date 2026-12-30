import '../../core/errors/app_error.dart';
import '../../core/form_provider.dart';
import '../../core/week_text.dart';
import '../../models/working_hours.dart';

/// Çalışma saatleri formu.
///
/// Yalnız başlangıç tarihini ve değiştirilen günleri tutar; diğer günler o tarihte
/// geçerli saatlerden okunur. Tarih değişince ve saatler yenilenince bu yüzden
/// kendiliğinden güncellenirler.
class HoursForm extends FormProvider {
  HoursForm(this.saved);

  static final days = [for (var day = DateTime.monday; day <= DateTime.sunday; day++) day];

  /// Backend'deki son hâli.
  WorkingHours saved;

  final _edited = <int, DayHours>{};
  DateTime? _from;

  /// Değişikliğin başladığı gün; bugünse `null`.
  DateTime? get from => _from;

  set from(DateTime? from) {
    _from = from;
    // Listedeki saatler de değişir; günlerin hatası eskimiştir.
    errors
      ..clear('validFrom')
      ..clear('days');
    notifyListeners();
  }

  Week? get _savedWeek => saved.at(_from);

  /// [day] gününün formdaki saati; girilmediyse `null`.
  DayHours? hoursOf(int day) => _edited[day] ?? _savedWeek?[day];

  /// Başlangıç tarihinde geçerli saatten farklı mı.
  bool isChanged(int day) => hoursOf(day) != _savedWeek?[day];

  bool get hasChanges => days.any(isChanged);

  /// Formdaki yedi gün; saati girilmemiş gün varsa `null`.
  Week? get week {
    final week = {for (final day in days) day: ?hoursOf(day)};
    return week.length == days.length ? week : null;
  }

  void setHours(Iterable<int> days, DayHours hours) {
    for (final day in days) {
      _edited[day] = hours;
    }
    errors.clear('days');
    notifyListeners();
  }

  /// Kaydedilen günleri bırakır; tarih seçili kalır.
  void clearEdits() {
    _edited.clear();
    notifyListeners();
  }

  @override
  Map<String, String> fieldErrorsOf(ApiError error) {
    if (error.hasCode('HOURS_OVERLAP')) {
      if ((error.body['dayOfWeek'], week) case (final int day, final week?)) {
        return {'days': WeekText.overlap(day, week)};
      }
    }
    return super.fieldErrorsOf(error);
  }
}
