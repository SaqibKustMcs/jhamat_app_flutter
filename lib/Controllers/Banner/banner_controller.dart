import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Models/Banner/banner_model.dart';
import '../../Services/Api/banner_api_service.dart';

class BannerController extends GetxController {
  final _api = BannerApiService();

  final RxList<BannerModel> carouselBanners = <BannerModel>[].obs;
  final RxList<BannerModel> modalBanners = <BannerModel>[].obs;
  final RxBool isLoadingCarousel = false.obs;
  final RxBool isLoadingModal = false.obs;

  // Banner ID seen this session (so modal only fires once per session)
  final Set<String> _shownThisSession = {};

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  Future<void> fetchAll() async {
    fetchCarousel();
    fetchModal();
  }

  Future<void> fetchCarousel() async {
    try {
      isLoadingCarousel.value = true;
      carouselBanners.value = await _api.getCarouselBanners();
    } finally {
      isLoadingCarousel.value = false;
    }
  }

  Future<void> fetchModal() async {
    try {
      isLoadingModal.value = true;
      modalBanners.value = await _api.getModalBanners();
    } finally {
      isLoadingModal.value = false;
    }
  }

  /// Returns modal banners that should be shown right now.
  /// - If `showOnce == true`, checks SharedPreferences (shown only once ever).
  /// - Otherwise, checks the in-memory session set (shown once per session).
  Future<List<BannerModel>> getPendingModalBanners() async {
    final prefs = await SharedPreferences.getInstance();
    final pending = <BannerModel>[];

    for (final banner in modalBanners) {
      if (banner.id == null) continue;
      final key = 'modal_shown_${banner.id}';

      if (banner.showOnce) {
        if (prefs.getBool(key) == true) continue; // already shown forever
      } else {
        if (_shownThisSession.contains(banner.id)) continue; // shown this session
      }
      pending.add(banner);
    }
    return pending;
  }

  /// Call this after a modal banner has been displayed.
  Future<void> markModalShown(BannerModel banner) async {
    if (banner.id == null) return;
    _shownThisSession.add(banner.id!);
    if (banner.showOnce) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('modal_shown_${banner.id}', true);
    }
  }
}
