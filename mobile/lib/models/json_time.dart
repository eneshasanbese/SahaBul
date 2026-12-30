import '../core/errors/app_error.dart';

/// Backend'in zaman değeri; okunamazsa [ServerError] fırlatır.
DateTime readTime(String text) => DateTime.tryParse(text) ?? (throw const ServerError());
