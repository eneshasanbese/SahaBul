import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../models/province.dart';
import '../repositories/province_repository.dart';
import '../widgets/sheets/select_sheet.dart';

/// "İl seç" penceresi; seçilmeden kapatılırsa `null` döndürür.
Future<Place?> showProvinceSheet(BuildContext context, Place? selected) {
  final provinces = context.read<ProvinceRepository>();
  return showSelectSheet(
    context,
    'İl seç',
    () async => [
      for (final province in await provinces.all())
        SelectOption(province.place, province.place.name),
    ],
    selected: selected,
    search: 'İl ara',
    emptyText: 'Eşleşen il yok.',
  );
}

/// Filtrenin "İlçe seç" penceresi. Dönen `null` ilçe "Bütün ilçeler"dir; pencerenin
/// seçilmeden kapanmasından ayrılır.
Future<({Place? place})?> showDistrictFilterSheet(
  BuildContext context,
  Place? province,
  Place? selected,
) {
  final provinces = context.read<ProvinceRepository>();
  return showSelectSheet<({Place? place})>(
    context,
    'İlçe seç',
    () async => [
      for (final item in await provinces.all())
        if (item.place == province)
          for (final district in item.districts) SelectOption((place: district), district.name),
    ],
    selected: (place: selected),
    first: const SelectOption((place: null), 'Bütün ilçeler'),
    search: 'İlçe ara',
    emptyText: 'Eşleşen ilçe yok.',
  );
}
