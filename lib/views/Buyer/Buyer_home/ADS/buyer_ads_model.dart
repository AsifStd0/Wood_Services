// views/Buyer/Buyer_home/ADS/buyer_ads_model.dart

class AdsModel {
  final String id;
  final String? serviceId;
  final AdService? service;
  final String status;
  final int position; // Keep as int
  final bool isActive;
  final DateTime startDate;
  final DateTime endDate;
  final String rejectionReason;
  final dynamic createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? approvedAt;
  final String? approvedBy;
  final bool isCurrentlyActive;

  AdsModel({
    required this.id,
    this.serviceId,
    this.service,
    required this.status,
    required this.position,
    required this.isActive,
    required this.startDate,
    required this.endDate,
    required this.rejectionReason,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.approvedAt,
    this.approvedBy,
    required this.isCurrentlyActive,
  });

  factory AdsModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse position (handles String or int)
    int parsePosition(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        // Try to parse string to int
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }

    // Helper function to safely parse boolean
    bool parseBool(dynamic value) {
      if (value == null) return false;
      if (value is bool) return value;
      if (value is String) {
        return value.toLowerCase() == 'true';
      }
      if (value is int) {
        return value == 1;
      }
      return false;
    }

    // Helper function to safely parse DateTime
    DateTime parseDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is DateTime) return value;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return DateTime.now();
        }
      }
      return DateTime.now();
    }

    return AdsModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      serviceId: json['serviceId'] is String
          ? json['serviceId'] as String
          : (json['serviceId'] is Map
                ? json['serviceId']['_id']?.toString()
                : null),
      service: json['serviceId'] is Map
          ? AdService.fromJson(json['serviceId'] as Map<String, dynamic>)
          : null,
      status: json['status']?.toString() ?? '',
      position: parsePosition(json['position']),
      isActive: parseBool(json['isActive']),
      startDate: parseDateTime(json['startDate']),
      endDate: parseDateTime(json['endDate']),
      rejectionReason: json['rejectionReason']?.toString() ?? '',
      createdBy: json['createdBy'],
      createdAt: parseDateTime(json['createdAt']),
      updatedAt: parseDateTime(json['updatedAt']),
      approvedAt: json['approvedAt'] != null
          ? parseDateTime(json['approvedAt'])
          : null,
      approvedBy: json['approvedBy']?.toString(),
      isCurrentlyActive: parseBool(json['isCurrentlyActive']),
    );
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isValid =>
      isActive && status == 'approved' && isCurrentlyActive && !isExpired;
}

class AdService {
  final String id;
  final String sellerId;
  final String title;
  final String shortDescription;
  final String category;
  final double price;
  final List<String> images;
  final Map<String, dynamic>? variants;

  AdService({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.shortDescription,
    required this.category,
    required this.price,
    required this.images,
    this.variants,
  });

  factory AdService.fromJson(Map<String, dynamic> json) {
    // Helper to parse price safely
    double parsePrice(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }

    // Helper to parse images list safely
    List<String> parseImages(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value
            .map((e) => e?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return [];
    }

    return AdService(
      id: json['_id']?.toString() ?? '',
      sellerId: json['sellerId'] is Map
          ? (json['sellerId']['_id']?.toString() ?? '')
          : (json['sellerId']?.toString() ?? ''),
      title: json['title']?.toString() ?? '',
      shortDescription: json['shortDescription']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      price: parsePrice(json['price']),
      images: parseImages(json['images']),
      variants: json['variants'] is Map
          ? Map<String, dynamic>.from(json['variants'] as Map)
          : null,
    );
  }
}
