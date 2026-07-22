import 'package:flutter/material.dart';
import 'package:cloth_shop_flutter/Constants/api_constants.dart';

enum BannerType { carousel, modal }

class BannerModel {
  final String? id;
  final BannerType type;
  final String title;
  final String imageUrl;
  final String linkType;
  final String? linkId;
  final String? linkUrl;
  final int sortOrder;
  final bool isActive;

  // Carousel-only
  final String subtitle;
  final String discount;
  final String description;
  final String buttonText;
  final String bgColorHex;
  final String gradientStartHex;
  final String gradientEndHex;

  // Modal-only
  final bool showOnce;

  const BannerModel({
    this.id,
    this.type = BannerType.carousel,
    required this.title,
    this.imageUrl = '',
    this.linkType = 'none',
    this.linkId,
    this.linkUrl,
    this.sortOrder = 0,
    this.isActive = true,
    this.subtitle = '',
    this.discount = '',
    this.description = '',
    this.buttonText = 'Shop Now',
    this.bgColorHex = '#FFF2EE',
    this.gradientStartHex = '#FFF2EE',
    this.gradientEndHex = '#FFE5DC',
    this.showOnce = false,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] ?? json['_id'],
      type: json['type'] == 'modal' ? BannerType.modal : BannerType.carousel,
      title: json['title'] ?? '',
      imageUrl: ApiConstants.fixMediaUrl(json['imageUrl'] ?? ''),
      linkType: json['linkType'] ?? 'none',
      linkId: json['linkId'],
      linkUrl: json['linkUrl'],
      sortOrder: json['sortOrder'] ?? 0,
      isActive: json['isActive'] ?? true,
      subtitle: json['subtitle'] ?? '',
      discount: json['discount'] ?? '',
      description: json['description'] ?? '',
      buttonText: json['buttonText'] ?? 'Shop Now',
      bgColorHex: json['bgColorHex'] ?? '#FFF2EE',
      gradientStartHex: json['gradientStartHex'] ?? '#FFF2EE',
      gradientEndHex: json['gradientEndHex'] ?? '#FFE5DC',
      showOnce: json['showOnce'] ?? false,
    );
  }

  Color get bgColor => _hexToColor(bgColorHex);
  Color get gradientStart => _hexToColor(gradientStartHex);
  Color get gradientEnd => _hexToColor(gradientEndHex);

  static Color _hexToColor(String hex) {
    try {
      final cleaned = hex.replaceAll('#', '');
      final value = int.parse(cleaned.length == 6 ? 'FF$cleaned' : cleaned, radix: 16);
      return Color(value);
    } catch (_) {
      return const Color(0xFFFFF2EE);
    }
  }
}
