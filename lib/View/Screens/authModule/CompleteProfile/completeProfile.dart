import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/Models/Shop/village_model.dart';
import 'package:cloth_shop_flutter/Services/Api/shop_api_service.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

class CompleteProfile extends StatefulWidget {
  const CompleteProfile({super.key});

  @override
  State<CompleteProfile> createState() => _CompleteProfileState();
}

class _CompleteProfileState extends State<CompleteProfile> {
  final ShopApiService _shopApiService = ShopApiService();
  List<VillageModel> _villages = [];
  bool _loadingVillages = true;

  TextStyle get _fieldLabelStyle => TextStyle(
        fontSize: 14,
        fontFamily: 'Nunito Sans',
        fontWeight: FontWeight.w600,
        color: headingColor.value,
      );

  /// Matches [InputFields] (radius 16, [inputFieldBackgroundColor], [hintColor] border).
  InputDecoration _profileInputDecoration({
    required String hintText,
    bool hasError = false,
  }) {
    final borderColor = hasError ? errorTxtColor.value : hintColor.value;
    return InputDecoration(
      fillColor: inputFieldBackgroundColor.value,
      filled: true,
      hintText: hintText,
      hintStyle: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        fontFamily: 'Nunito Sans',
        color: grey2.value,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor.value, width: 1),
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(text, style: _fieldLabelStyle);

  BoxDecoration _profileFieldBoxDecoration({bool hasError = false}) {
    final borderColor = hasError ? errorTxtColor.value : hintColor.value;
    return BoxDecoration(
      color: inputFieldBackgroundColor.value,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor, width: 1),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadVillages();
  }

  Future<void> _loadVillages() async {
    try {
      final list = await _shopApiService.getVillages(status: 'active');
      if (!mounted) return;
      final auth = Get.find<AuthController>();
      setState(() {
        _villages = list;
        _loadingVillages = false;
      });
      _applySavedVillage(auth);
    } catch (_) {
      if (mounted) {
        setState(() => _loadingVillages = false);
      }
    }
  }

  void _applySavedVillage(AuthController auth) {
    final raw = auth.currentUser.value?.village;
    if (raw == null || raw.isEmpty) return;
    for (final x in _villages) {
      if (x.id == raw || x.name == raw) {
        auth.profileSelectedVillage.value = x;
        break;
      }
    }
  }

  void _showVillageBottomSheet(BuildContext context, AuthController auth) {
    if (_loadingVillages || _villages.isEmpty) return;

    final searchController = TextEditingController();
    List<VillageModel> filtered = List<VillageModel>.from(_villages);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              void applyFilter(String q) {
                final lower = q.trim().toLowerCase();
                setModalState(() {
                  if (lower.isEmpty) {
                    filtered = List<VillageModel>.from(_villages);
                  } else {
                    filtered = _villages
                        .where((v) => (v.name ?? '').toLowerCase().contains(lower))
                        .toList();
                  }
                });
              }

              return Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 18, top: 24),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.72,
                  child: Column(
                    children: [
                      Container(
                        height: 7,
                        width: 105,
                        decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(100)),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(color: background.value, borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const SizedBox(width: 30),
                                    Text(
                                      'Select Village',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontFamily: 'Nunito Sans',
                                        fontWeight: FontWeight.w600,
                                        color: darkGrey.value,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => Navigator.of(sheetContext).pop(),
                                      child: Icon(Icons.clear, color: darkGrey.value),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                TextField(
                                  controller: searchController,
                                  onChanged: applyFilter,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                    fontSize: 16,
                                    fontFamily: 'Nunito Sans',
                                    color: textHeadingColor.value,
                                  ),
                                  decoration: _profileInputDecoration(hintText: 'Search villages...').copyWith(
                                    prefixIcon: Icon(Icons.search, color: grey2.value),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: filtered.isEmpty
                                      ? Center(
                                          child: Text(
                                            'No villages found',
                                            style: TextStyle(color: grey2.value, fontSize: 16, fontFamily: 'Nunito Sans'),
                                          ),
                                        )
                                      : ListView.separated(
                                          itemCount: filtered.length,
                                          separatorBuilder: (_, __) => Divider(height: 1, color: grey2.value.withValues(alpha: 0.25)),
                                          itemBuilder: (context, index) {
                                            final village = filtered[index];
                                            return InkWell(
                                              onTap: () {
                                                auth.profileSelectedVillage.value = village;
                                                if (auth.profileVillageError.value.isNotEmpty) {
                                                  auth.profileVillageError.value = '';
                                                }
                                                Navigator.of(sheetContext).pop();
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            village.name ?? '',
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontFamily: 'Nunito Sans',
                                                              fontWeight: FontWeight.w600,
                                                              color: darkGrey.value,
                                                            ),
                                                          ),
                                                          if (village.description != null && village.description!.isNotEmpty)
                                                            Padding(
                                                              padding: const EdgeInsets.only(top: 4),
                                                              child: Text(
                                                                village.description!,
                                                                maxLines: 2,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: TextStyle(
                                                                  fontSize: 13,
                                                                  fontFamily: 'Nunito Sans',
                                                                  fontWeight: FontWeight.w400,
                                                                  color: grey2.value,
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    Icon(Icons.arrow_forward_ios, size: 16, color: grey2.value),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    ).whenComplete(searchController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find<AuthController>();
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        controllerToast(
          'Profile Required',
          'Please complete your profile to continue',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: primaryColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
      },
      child: Scaffold(
        backgroundColor: background.value,
        resizeToAvoidBottomInset: true,
        body: Container(
          width: double.infinity,
          decoration: BoxDecoration(color: background.value),
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(bottom: keyboardBottom + bottomSafe + 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      SizedBox(
                        height: 220,
                        width: double.infinity,
                        child: SvgPicture.asset(
                          'assets/images/Group 14.svg',
                          fit: BoxFit.fill,
                          colorFilter: ColorFilter.mode(primaryColor.value, BlendMode.srcIn),
                        ),
                      ),
                      Positioned.fill(
                        child: Center(
                          child: Image.asset(
                            'assets/images/white_logo_transparent.png',
                            height: 100,
                            width: 100,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Complete Your Profile',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      fontFamily: 'Nunito Sans',
                      fontWeight: FontWeight.w600,
                      color: headingColor.value,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22.0),
                    child: Text(
                      'Please fill in your details to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Nunito Sans',
                        fontWeight: FontWeight.w400,
                        color: textHeadingColor.value,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Full Name'),
                        const SizedBox(height: 8),
                        InputFields(
                          textController: controller.profileFullNameController,
                          headerText: 'Full Name',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Icon(Icons.person_outline, color: placeholderColor),
                          ),
                          hintText: 'Enter your full name',
                          hasHeader: true,
                          onChange: (val) {
                            if (controller.profileFullNameError.value.isNotEmpty) {
                              controller.profileFullNameError.value = '';
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => controller.profileFullNameError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.profileFullNameError.value,
                                  style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Phone Number'),
                        const SizedBox(height: 8),
                        Obx(
                          () => PhoneFormField(
                            controller: controller.profilePhoneController,
                            countrySelectorNavigator: CountrySelectorNavigator.modalBottomSheet(
                              height: Get.height * 0.5,
                              titleStyle: TextStyle(fontFamily: 'Nunito Sans', fontSize: 16, fontWeight: FontWeight.w600, color: headingColor.value),
                              subtitleStyle: TextStyle(fontFamily: 'Nunito Sans', fontSize: 12, color: grey2.value),
                              searchBoxDecoration: InputDecoration(
                                fillColor: inputFieldBackgroundColor.value,
                                filled: true,
                                hintText: 'Search',
                                hintStyle: TextStyle(color: grey2.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: hintColor.value, width: 1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(width: 1, color: primaryColor.value),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                            onChanged: (phoneNumber) {
                              if (controller.profilePhoneError.value.isNotEmpty) {
                                controller.profilePhoneError.value = '';
                              }
                            },
                            enabled: true,
                            isCountrySelectionEnabled: true,
                            isCountryButtonPersistent: true,
                            countryButtonStyle: CountryButtonStyle(
                              showDialCode: true,
                              showIsoCode: false,
                              showFlag: true,
                              flagSize: 16,
                              textStyle: TextStyle(fontFamily: 'Nunito Sans', fontSize: 16, fontWeight: FontWeight.w600, color: headingColor.value),
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                              fontSize: 16,
                              fontFamily: 'Nunito Sans',
                              color: textHeadingColor.value,
                            ),
                            decoration: _profileInputDecoration(
                              hintText: 'Enter your phone number',
                              hasError: controller.profilePhoneError.value.isNotEmpty,
                            ).copyWith(
                              hintStyle: TextStyle(color: placeholderColor, fontSize: 14, fontFamily: 'Nunito Sans', fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => controller.profilePhoneError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.profilePhoneError.value,
                                  style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Village'),
                        const SizedBox(height: 8),
                        Obx(
                          () {
                            controller.profileSelectedVillage.value;
                            final err = controller.profileVillageError.value.isNotEmpty;
                            return _loadingVillages
                                ? Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    decoration: _profileFieldBoxDecoration(hasError: false),
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor.value),
                                    ),
                                  )
                                : Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _villages.isEmpty ? null : () => _showVillageBottomSheet(context, controller),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: _profileFieldBoxDecoration(hasError: err),
                                        child: Row(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 11.0, horizontal: 8),
                                              child: Icon(Icons.location_city_outlined, color: placeholderColor),
                                            ),
                                            Expanded(
                                              child: Text(
                                                controller.profileSelectedVillage.value?.name ?? 'Select village',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 1,
                                                  fontSize: 16,
                                                  fontFamily: 'Nunito Sans',
                                                  color: controller.profileSelectedVillage.value != null
                                                      ? textHeadingColor.value
                                                      : placeholderColor,
                                                ),
                                              ),
                                            ),
                                            Icon(Icons.keyboard_arrow_down_rounded, color: grey2.value),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => controller.profileVillageError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.profileVillageError.value,
                                  style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Country'),
                        const SizedBox(height: 8),
                        InputFields(
                          textController: controller.profileCountryController,
                          headerText: 'Country',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Icon(Icons.public_outlined, color: placeholderColor),
                          ),
                          hintText: 'Enter your country',
                          hasHeader: true,
                          onChange: (val) {
                            if (controller.profileCountryError.value.isNotEmpty) {
                              controller.profileCountryError.value = '';
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => controller.profileCountryError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.profileCountryError.value,
                                  style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Home Address'),
                        const SizedBox(height: 8),
                        InputFields(
                          textController: controller.profileAddressController,
                          headerText: 'Home Address',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Icon(Icons.home_outlined, color: placeholderColor),
                          ),
                          hintText: 'Enter your home address',
                          hasHeader: true,
                          onChange: (val) {
                            if (controller.profileAddressError.value.isNotEmpty) {
                              controller.profileAddressError.value = '';
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => controller.profileAddressError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.profileAddressError.value,
                                  style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel('Zipcode'),
                        const SizedBox(height: 8),
                        InputFields(
                          textController: controller.profileZipcodeController,
                          headerText: 'Zipcode',
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15.0),
                            child: Icon(Icons.markunread_mailbox_outlined, color: placeholderColor),
                          ),
                          hintText: 'Enter your zipcode',
                          hasHeader: true,
                          onChange: (val) {
                            if (controller.profileZipcodeError.value.isNotEmpty) {
                              controller.profileZipcodeError.value = '';
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => controller.profileZipcodeError.value.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  controller.profileZipcodeError.value,
                                  style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: 'Nunito Sans'),
                                ),
                              ),
                            )
                          : const SizedBox(height: 8),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Obx(
                      () => CustomButton(
                        title: controller.isLoading.value ? 'Completing...' : 'Complete Profile',
                        onTap: controller.isLoading.value
                            ? () {}
                            : () async {
                                await controller.completeProfile();
                              },
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
