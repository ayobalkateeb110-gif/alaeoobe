import 'package:flutter/material.dart';

enum ProductCategory {
  phones,
  accessories,
  digitalServices,
  softwareServices,
  screens,
  hardwareRepair,
}

extension ProductCategoryExt on ProductCategory {
  String get id => name;

  String get label {
    switch (this) {
      case ProductCategory.phones:
        return 'الأجهزة الذكية';
      case ProductCategory.accessories:
        return 'الإكسسوارات';
      case ProductCategory.digitalServices:
        return 'الخدمات الرقمية';
      case ProductCategory.softwareServices:
        return 'السوفتوير والسيرفرات';
      case ProductCategory.screens:
        return 'الشاشات والقطع';
      case ProductCategory.hardwareRepair:
        return 'صيانة الهاردوير';
    }
  }

  String get shortLabel {
    switch (this) {
      case ProductCategory.phones:
        return 'الأجهزة';
      case ProductCategory.accessories:
        return 'إكسسوارات';
      case ProductCategory.digitalServices:
        return 'رقمية';
      case ProductCategory.softwareServices:
        return 'سوفتوير';
      case ProductCategory.screens:
        return 'شاشات';
      case ProductCategory.hardwareRepair:
        return 'صيانة';
    }
  }

  IconData get icon {
    switch (this) {
      case ProductCategory.phones:
        return Icons.smartphone_rounded;
      case ProductCategory.accessories:
        return Icons.headphones_rounded;
      case ProductCategory.digitalServices:
        return Icons.sports_esports_rounded;
      case ProductCategory.softwareServices:
        return Icons.memory_rounded;
      case ProductCategory.screens:
        return Icons.screenshot_rounded;
      case ProductCategory.hardwareRepair:
        return Icons.build_circle_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ProductCategory.phones:
        return const Color(0xFF2563EB);
      case ProductCategory.accessories:
        return const Color(0xFF0891B2);
      case ProductCategory.digitalServices:
        return const Color(0xFF7C3AED);
      case ProductCategory.softwareServices:
        return const Color(0xFFEA580C);
      case ProductCategory.screens:
        return const Color(0xFF059669);
      case ProductCategory.hardwareRepair:
        return const Color(0xFFDC2626);
    }
  }

  static ProductCategory fromString(String? value) {
    return ProductCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ProductCategory.phones,
    );
  }
}

enum ProductTag { none, deal, newArrival, hot }

extension ProductTagExt on ProductTag {
  String get code {
    switch (this) {
      case ProductTag.none:
        return '';
      case ProductTag.deal:
        return 'deal';
      case ProductTag.newArrival:
        return 'new';
      case ProductTag.hot:
        return 'hot';
    }
  }

  String get label {
    switch (this) {
      case ProductTag.none:
        return 'بدون وسم';
      case ProductTag.deal:
        return 'عروض اليوم';
      case ProductTag.newArrival:
        return 'وصل حديثاً';
      case ProductTag.hot:
        return 'الأكثر طلباً';
    }
  }

  Color get color {
    switch (this) {
      case ProductTag.none:
        return Colors.grey;
      case ProductTag.deal:
        return const Color(0xFFDC2626);
      case ProductTag.newArrival:
        return const Color(0xFF059669);
      case ProductTag.hot:
        return const Color(0xFFD97706);
    }
  }

  static ProductTag fromCode(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'deal':
        return ProductTag.deal;
      case 'new':
      case 'newarrival':
        return ProductTag.newArrival;
      case 'hot':
        return ProductTag.hot;
      default:
        return ProductTag.none;
    }
  }
}

class Product {
  final String id;
  final ProductCategory category;
  final String brand;
  final String name;
  final double priceUsd;
  final String description;
  final String imageUrl;
  final bool available;
  final ProductTag tag;
  final bool isRemoteOnly;

  const Product({
    required this.id,
    required this.category,
    required this.brand,
    required this.name,
    required this.priceUsd,
    this.description = '',
    this.imageUrl = '',
    this.available = true,
    this.tag = ProductTag.none,
    this.isRemoteOnly = false,
  });

  Product copyWith({
    String? id,
    ProductCategory? category,
    String? brand,
    String? name,
    double? priceUsd,
    String? description,
    String? imageUrl,
    bool? available,
    ProductTag? tag,
    bool? isRemoteOnly,
  }) {
    return Product(
      id: id ?? this.id,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      name: name ?? this.name,
      priceUsd: priceUsd ?? this.priceUsd,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      available: available ?? this.available,
      tag: tag ?? this.tag,
      isRemoteOnly: isRemoteOnly ?? this.isRemoteOnly,
    );
  }

  Product applyOverride(Map<String, dynamic> data) {
    return copyWith(
      name: (data['name'] as String?)?.isNotEmpty == true ? data['name'] as String : name,
      brand: (data['brand'] as String?)?.isNotEmpty == true ? data['brand'] as String : brand,
      priceUsd: data['priceUsd'] is num ? (data['priceUsd'] as num).toDouble() : priceUsd,
      description: data['description'] is String ? data['description'] as String : description,
      imageUrl: data['imageUrl'] is String ? data['imageUrl'] as String : imageUrl,
      available: data['available'] is bool ? data['available'] as bool : available,
      tag: data['tag'] is String ? ProductTagExt.fromCode(data['tag'] as String) : tag,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'category': category.id,
      'brand': brand,
      'name': name,
      'priceUsd': priceUsd,
      'description': description,
      'imageUrl': imageUrl,
      'available': available,
      'tag': tag.code,
      'isRemoteOnly': isRemoteOnly,
    };
  }

  factory Product.fromRemoteFirestore(String docId, Map<String, dynamic> data) {
    return Product(
      id: docId,
      category: ProductCategoryExt.fromString(data['category'] as String?),
      brand: (data['brand'] as String?) ?? 'عام',
      name: (data['name'] as String?) ?? 'منتج بدون اسم',
      priceUsd: data['priceUsd'] is num ? (data['priceUsd'] as num).toDouble() : 0,
      description: (data['description'] as String?) ?? '',
      imageUrl: (data['imageUrl'] as String?) ?? '',
      available: data['available'] is bool ? data['available'] as bool : true,
      tag: ProductTagExt.fromCode(data['tag'] as String?),
      isRemoteOnly: true,
    );
  }
}
