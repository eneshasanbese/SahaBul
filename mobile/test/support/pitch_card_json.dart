/// Backend'in `PitchCardResponse` cevabı; [changes] örnekteki alanların yerini alır.
Map<String, dynamic> pitchCardJson(int id, [Map<String, dynamic> changes = const {}]) => {
  'id': id,
  'businessName': 'İşletme $id',
  'name': 'A Sahası',
  'districtName': 'Kadıköy',
  'coverPhotoId': null,
  'averageRating': 4.6,
  'reviewCount': 38,
  'lowestPrice': 1000,
  'highestPrice': 1500,
  'slotPrice': null,
  'visible': true,
  ...changes,
};

/// Oyunculara görünmeyen favori saha.
Map<String, dynamic> hiddenPitchCardJson(int id) =>
    pitchCardJson(id, {'lowestPrice': null, 'highestPrice': null, 'visible': false});
