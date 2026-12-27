class BannerModel {
  final String id;
  final String imageUrl;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final String targetType; // product | coupon | none
  final String targetValue;
  final int sortOrder;
  final bool isActive;

  const BannerModel({
    required this.id,
    required this.imageUrl,
    required this.titleAr,
    required this.titleEn,
    this.subtitleAr = '',
    this.subtitleEn = '',
    this.targetType = 'none',
    this.targetValue = '',
    this.sortOrder = 0,
    this.isActive = true,
  });

  String localizedTitle(bool isArabic) => isArabic ? titleAr : titleEn;
  String localizedSubtitle(bool isArabic) => isArabic ? subtitleAr : subtitleEn;

  Map<String, dynamic> toMap() => {
        'imageUrl': imageUrl,
        'title_ar': titleAr,
        'title_en': titleEn,
        'subtitle_ar': subtitleAr,
        'subtitle_en': subtitleEn,
        'targetType': targetType,
        'targetValue': targetValue,
        'sortOrder': sortOrder,
        'isActive': isActive,
      };

  factory BannerModel.fromMap(String id, Map<String, dynamic> map) {
    return BannerModel(
      id: id,
      imageUrl: (map['imageUrl'] ?? '').toString(),
      titleAr: (map['title_ar'] ?? '').toString(),
      titleEn: (map['title_en'] ?? map['title_ar'] ?? '').toString(),
      subtitleAr: (map['subtitle_ar'] ?? '').toString(),
      subtitleEn: (map['subtitle_en'] ?? map['subtitle_ar'] ?? '').toString(),
      targetType: (map['targetType'] ?? 'none').toString(),
      targetValue: (map['targetValue'] ?? '').toString(),
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] != false,
    );
  }
}
