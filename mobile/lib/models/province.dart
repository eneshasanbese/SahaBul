import '../core/errors/app_error.dart';

/// İlin veya ilçenin kimliği ve adı.
typedef Place = ({int id, String name});

/// İl ve Türk alfabesi sırasıyla ilçeleri.
class Province {
  const Province(this.place, this.districts);

  final Place place;
  final List<Place> districts;

  /// Beklenmeyen veride [ServerError] fırlatır.
  static List<Province> listFromJson(dynamic json) => switch (json) {
    final List<dynamic> rows => [for (final row in rows) _fromJson(row)],
    _ => throw const ServerError(),
  };

  static Province _fromJson(dynamic json) => switch (json) {
    {'districts': final List<dynamic> districts} => Province(_placeFromJson(json), [
      for (final district in districts) _placeFromJson(district),
    ]),
    _ => throw const ServerError(),
  };

  static Place _placeFromJson(dynamic json) => switch (json) {
    {'id': final int id, 'name': final String name} => (id: id, name: name),
    _ => throw const ServerError(),
  };
}
