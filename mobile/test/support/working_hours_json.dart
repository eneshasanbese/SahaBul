/// Yedi gün, 10:00–02:00; [changes] gün numarası → (açılış, kapanış), kapalıysa `null`.
List<Map<String, dynamic>> weekJson([Map<int, (int, int)?> changes = const {}]) => [
  for (var day = 1; day <= 7; day++)
    if (changes.containsKey(day) ? changes[day] : (10, 2) case final hours)
      {'dayOfWeek': day, 'openHour': hours?.$1, 'closeHour': hours?.$2},
];

/// Backend'in `WorkingHoursResponse` cevabı; [upcoming] tarih → o tarihte başlayan saatler.
Map<String, dynamic> workingHoursJson({
  List<Map<String, dynamic>>? current,
  Map<String, List<Map<String, dynamic>>> upcoming = const {},
}) => {
  'current': current ?? weekJson(),
  'upcoming': [
    for (final MapEntry(key: from, value: days) in upcoming.entries)
      {'validFrom': from, 'days': days},
  ],
};

/// Çalışma saati hiç girilmemiş saha.
const noHoursJson = {'current': null, 'upcoming': <Object>[]};
