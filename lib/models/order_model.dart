import 'package:cloud_firestore/cloud_firestore.dart';

class OrderAddress {
  final String city;
  final String district;
  final String street;
  final String buildingNotes;
  final double lat;
  final double lng;
  final String googleMapsUrl;

  const OrderAddress({
    required this.city,
    required this.district,
    required this.street,
    this.buildingNotes = '',
    required this.lat,
    required this.lng,
    required this.googleMapsUrl,
  });

  Map<String, dynamic> toMap() => {
        'city': city,
        'district': district,
        'street': street,
        'buildingNotes': buildingNotes,
        'lat': lat,
        'lng': lng,
        'googleMapsUrl': googleMapsUrl,
      };

  factory OrderAddress.fromMap(Map<String, dynamic> map) {
    final lat = (map['lat'] as num?)?.toDouble() ?? 24.7136;
    final lng = (map['lng'] as num?)?.toDouble() ?? 46.6753;
    return OrderAddress(
      city: (map['city'] ?? '').toString(),
      district: (map['district'] ?? '').toString(),
      street: (map['street'] ?? '').toString(),
      buildingNotes: (map['buildingNotes'] ?? '').toString(),
      lat: lat,
      lng: lng,
      googleMapsUrl: (map['googleMapsUrl'] ??
              'https://google.com')
          .toString(),
    );
  }
}

class OrderLineItem {
  final String productId;
  final String nameAr;
  final String nameEn;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final String image;

  const OrderLineItem({
    required this.productId,
    required this.nameAr,
    required this.nameEn,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    this.image = '',
  });

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name_ar': nameAr,
        'name_en': nameEn,
        'unitPrice': double.parse(unitPrice.toStringAsFixed(2)),
        'quantity': quantity,
        'lineTotal': double.parse(lineTotal.toStringAsFixed(2)),
        'image': image,
      };

  factory OrderLineItem.fromMap(Map<String, dynamic> map) {
    return OrderLineItem(
      productId: (map['productId'] ?? '').toString(),
      nameAr: (map['name_ar'] ?? '').toString(),
      nameEn: (map['name_en'] ?? map['name_ar'] ?? '').toString(),
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      lineTotal: (map['lineTotal'] as num?)?.toDouble() ?? 0.0,
      image: (map['image'] ?? '').toString(),
    );
  }
}

class OrderModel {
  final String id;
  final String orderNumber; // e.g., #SA-1001
  final String userId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String idempotencyKey;
  final List<OrderLineItem> items;
  final double subtotal;
  final double discount;
  final String? couponCode;
  final double deliveryFee;
  final double codFee;
  final double vatRate;
  final bool pricesIncludeVat;
  final double vatAmount;
  final double total;
  final String paymentMethod; // mada | apple_pay | card | cod
  final String paymentStatus; // pending | paid | failed | cod_pending
  final String? paymentRef;
  final String status; // received | preparing | out_for_delivery | delivered | cancelled
  final String? shippingCompany; // smsa | aramex | redbox | private_courier | none
  final String? trackingNumber;
  final OrderAddress address;
  final String zatcaQrBase64;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.idempotencyKey,
    required this.items,
    required this.subtotal,
    required this.discount,
    this.couponCode,
    required this.deliveryFee,
    required this.codFee,
    required this.vatRate,
    required this.pricesIncludeVat,
    required this.vatAmount,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    this.paymentRef,
    required this.status,
    this.shippingCompany,
    this.trackingNumber,
    required this.address,
    required this.zatcaQrBase64,
    required this.createdAt,
  });

  OrderModel copyWith({
    String? status,
    String? paymentStatus,
    String? paymentRef,
    String? shippingCompany,
    String? trackingNumber,
  }) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      userId: userId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      idempotencyKey: idempotencyKey,
      items: items,
      subtotal: subtotal,
      discount: discount,
      couponCode: couponCode,
      deliveryFee: deliveryFee,
      codFee: codFee,
      vatRate: vatRate,
      pricesIncludeVat: pricesIncludeVat,
      vatAmount: vatAmount,
      total: total,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentRef: paymentRef ?? this.paymentRef,
      status: status ?? this.status,
      shippingCompany: shippingCompany ?? this.shippingCompany,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      address: address,
      zatcaQrBase64: zatcaQrBase64,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'orderNumber': orderNumber,
        'userId': userId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerEmail': customerEmail,
        'idempotencyKey': idempotencyKey,
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': double.parse(subtotal.toStringAsFixed(2)),
        'discount': double.parse(discount.toStringAsFixed(2)),
        'couponCode': couponCode,
        'deliveryFee': double.parse(deliveryFee.toStringAsFixed(2)),
        'codFee': double.parse(codFee.toStringAsFixed(2)),
        'vatRate': vatRate,
        'pricesIncludeVat': pricesIncludeVat,
        'vatAmount': double.parse(vatAmount.toStringAsFixed(2)),
        'total': double.parse(total.toStringAsFixed(2)),
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'paymentRef': paymentRef,
        'status': status,
        'shippingCompany': shippingCompany,
        'trackingNumber': trackingNumber,
        'address': address.toMap(),
        'zatcaQrBase64': zatcaQrBase64,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final rawCreated = map['createdAt'];
    final created = rawCreated is Timestamp
        ? rawCreated.toDate()
        : (rawCreated is String
            ? (DateTime.tryParse(rawCreated) ?? DateTime.now())
            : DateTime.now());
    return OrderModel(
      id: id,
      orderNumber: (map['orderNumber'] ?? '#SA-1000').toString(),
      userId: (map['userId'] ?? '').toString(),
      customerName: (map['customerName'] ?? '').toString(),
      customerPhone: (map['customerPhone'] ?? '').toString(),
      customerEmail: (map['customerEmail'] ?? '').toString(),
      idempotencyKey: (map['idempotencyKey'] ?? '').toString(),
      items: (map['items'] as List<dynamic>?)
              ?.map((e) =>
                  OrderLineItem.fromMap(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          const [],
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      couponCode: map['couponCode']?.toString(),
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      codFee: (map['codFee'] as num?)?.toDouble() ?? 0.0,
      vatRate: (map['vatRate'] as num?)?.toDouble() ?? 15.0,
      pricesIncludeVat: map['pricesIncludeVat'] == true,
      vatAmount: (map['vatAmount'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: (map['paymentMethod'] ?? 'cod').toString(),
      paymentStatus: (map['paymentStatus'] ?? 'cod_pending').toString(),
      paymentRef: map['paymentRef']?.toString(),
      status: (map['status'] ?? 'received').toString(),
      shippingCompany: map['shippingCompany']?.toString(),
      trackingNumber: map['trackingNumber']?.toString(),
      address: OrderAddress.fromMap(
        Map<String, dynamic>.from((map['address'] as Map?) ?? {}),
      ),
      zatcaQrBase64: (map['zatcaQrBase64'] ?? '').toString(),
      createdAt: created,
    );
  }
}
