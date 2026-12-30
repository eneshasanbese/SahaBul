import 'package:flutter/foundation.dart';

import '../core/errors/app_error.dart';
import 'province.dart';

/// Başvurunun durumu.
enum BusinessStatus {
  /// Başvuru hiç gönderilmedi; backend'de karşılığı yoktur.
  none(''),
  pending('PENDING'),
  rejected('REJECTED'),
  approved('APPROVED');

  const BusinessStatus(this.code);

  /// Backend'deki adı.
  final String code;

  static final byCode = {
    for (final status in values)
      if (status != none) status.code: status,
  };
}

/// İşletme formunun değerleri; yazıların baştaki ve sondaki boşluğu atılır.
@immutable
class BusinessInfo {
  BusinessInfo({
    required String name,
    required this.phone,
    required this.province,
    required this.district,
    required String address,
    required String taxNumber,
  }) : name = name.trim(),
       address = address.trim(),
       taxNumber = taxNumber.trim();

  final String name;

  /// "+90" ile başlar; yazılmadıysa boştur.
  final String phone;
  final Place? province;
  final Place? district;
  final String address;
  final String taxNumber;

  (String, String, Place?, Place?, String, String) get _fields =>
      (name, phone, province, district, address, taxNumber);

  @override
  bool operator ==(Object other) => other is BusinessInfo && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// Sahibin işletmesi veya başvurusu; backend'in `BusinessResponse` cevabı.
class Business {
  const Business._({required this.status, required this.info, this.rejectionReason});

  /// Beklenmeyen veride [ServerError] fırlatır.
  factory Business.fromJson(dynamic json) {
    if (json case {
      'status': final String code,
      'name': final String name,
      'phone': final String phone,
      'provinceId': final int provinceId,
      'provinceName': final String provinceName,
      'districtId': final int districtId,
      'districtName': final String districtName,
      'address': final String address,
      'taxNumber': final String taxNumber,
      'rejectionReason': final String? rejectionReason,
    }) {
      if (BusinessStatus.byCode[code] case final status?) {
        return Business._(
          status: status,
          info: BusinessInfo(
            name: name,
            phone: phone,
            province: (id: provinceId, name: provinceName),
            district: (id: districtId, name: districtName),
            address: address,
            taxNumber: taxNumber,
          ),
          rejectionReason: rejectionReason,
        );
      }
    }
    throw const ServerError();
  }

  /// Başvurusunu hiç göndermemiş sahip.
  static final none = Business._(
    status: BusinessStatus.none,
    info: BusinessInfo(
      name: '',
      phone: '',
      province: null,
      district: null,
      address: '',
      taxNumber: '',
    ),
  );

  final BusinessStatus status;
  final BusinessInfo info;

  /// Yöneticinin gerekçesi; yalnız reddedilen başvuruda.
  final String? rejectionReason;
}
