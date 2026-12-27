class DeliveryZoneModel {
  final String id;
  final String cityAr;
  final String cityEn;
  final String districtAr;
  final String districtEn;
  final double fee;
  final bool isActive;

  const DeliveryZoneModel({
    required this.id,
    required this.cityAr,
    required this.cityEn,
    this.districtAr = '',
    this.districtEn = '',
    required this.fee,
    this.isActive = true,
  });

  String localizedCity(bool isArabic) => isArabic ? cityAr : cityEn;
  String localizedDistrict(bool isArabic) => isArabic ? districtAr : districtEn;

  String displayLabel(bool isArabic) {
    final city = localizedCity(isArabic);
    final district = localizedDistrict(isArabic);
    return district.isEmpty ? city : '$city - $district';
  }

  Map<String, dynamic> toMap() => {
        'city_ar': cityAr,
        'city_en': cityEn,
        'district_ar': districtAr,
        'district_en': districtEn,
        'fee': double.parse(fee.toStringAsFixed(2)),
        'isActive': isActive,
      };

  factory DeliveryZoneModel.fromMap(String id, Map<String, dynamic> map) {
    return DeliveryZoneModel(
      id: id,
      cityAr: (map['city_ar'] ?? '').toString(),
      cityEn: (map['city_en'] ?? map['city_ar'] ?? '').toString(),
      districtAr: (map['district_ar'] ?? '').toString(),
      districtEn: (map['district_en'] ?? map['district_ar'] ?? '').toString(),
      fee: (map['fee'] as num?)?.toDouble() ?? 15.0,
      isActive: map['isActive'] != false,
    );
  }
}
