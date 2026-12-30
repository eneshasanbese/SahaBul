import '../core/errors/app_error.dart';

/// Backend'in zaman değeri; okunamazsa [ServerError] fırlatır.
DateTime readTime(String text) => DateTime.tryParse(text) ?? (throw const ServerError());

/// Backend'in tarih değeri ("2027-01-01"), saat 00:00; okunamazsa [ServerError]
/// fırlatır.
DateTime readDate(String text) {
  final date = readTime(text);
  return DateTime.utc(date.year, date.month, date.day);
}

/// "2027-01-01".
String writeDate(DateTime date) => date.toIso8601String().split('T').first;
