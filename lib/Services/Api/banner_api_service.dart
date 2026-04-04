import '../../Models/Banner/banner_model.dart';
import '../dataService.dart';

class BannerApiService {
  Future<List<BannerModel>> getCarouselBanners() => _fetch('/banners/carousel');
  Future<List<BannerModel>> getModalBanners() => _fetch('/banners/modal');

  Future<List<BannerModel>> _fetch(String endpoint) async {
    final List<BannerModel> result = [];
    try {
      final response = await DataService().genericDioGetCall(endpoint);
      if (response != null && response.statusCode != null && response.statusCode! <= 201) {
        var data = response.data;
        if (data is Map && data['data'] != null) data = data['data'];
        if (data is List) {
          for (final item in data) {
            try {
              result.add(BannerModel.fromJson(item));
            } catch (e) {
              print('❌ Banner parse error: $e');
            }
          }
        }
      }
    } catch (e) {
      print('❌ BannerApiService error ($endpoint): $e');
    }
    return result;
  }
}
