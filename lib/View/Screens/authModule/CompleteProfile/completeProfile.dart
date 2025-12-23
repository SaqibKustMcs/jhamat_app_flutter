import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Controllers/Auth/auth_controller.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

class CompleteProfile extends StatelessWidget {
  const CompleteProfile({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find<AuthController>();

    return WillPopScope(
      onWillPop: () async {
        // Prevent back navigation - user must complete profile
        Get.snackbar(
          'Profile Required',
          'Please complete your profile to continue',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: primaryColor.value,
          colorText: btnTxtColor.value,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: background.value,
        body: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width,
            color: background.value,
            child: Column(
              children: [
                // Header with gradient
                Stack(
                  children: [
                    Container(
                      height: 250,
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.zero,
                      child: SvgPicture.asset("assets/images/Group 14.svg", fit: BoxFit.fill, height: 250, width: MediaQuery.of(context).size.width),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Text(
                    "Complete Your Profile",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: headingColor.value),
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22.0),
                  child: Text(
                    'Please fill in your details to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: textHeadingColor.value),
                  ),
                ),

                const SizedBox(height: 30),

                // Full Name Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.profileFullNameController,
                    headerText: "Full Name",
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: Icon(Icons.person_outline, color: placeholderColor),
                    ),
                    hintText: "Enter your full name",
                    hasHeader: true,
                    onChange: (val) {
                      if (controller.profileFullNameError.value.isNotEmpty) {
                        controller.profileFullNameError.value = '';
                      }
                    },
                  ),
                ),

                // Error message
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
                                style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              ),
                            ),
                          )
                        : const SizedBox(height: 8),
                  ),
                ),

                const SizedBox(height: 16),

                // Phone Number Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Phone Number",
                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: headingColor.value),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 50,
                        child: PhoneFormField(
                          controller: controller.profilePhoneController,
                          countrySelectorNavigator: CountrySelectorNavigator.modalBottomSheet(
                            height: Get.height * 0.5,
                            titleStyle: TextStyle(fontFamily: 'Nunito Sans', fontSize: 16, fontWeight: FontWeight.w600, color: headingColor.value),
                            subtitleStyle: TextStyle(fontFamily: 'Nunito Sans', fontSize: 12, color: grey2.value),
                            searchBoxDecoration: InputDecoration(
                              fillColor: cardColor.value,
                              filled: true,
                              hintText: "Search",
                              hintStyle: TextStyle(color: grey2.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(7)),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(width: 1, color: primaryColor.value),
                                borderRadius: BorderRadius.circular(7),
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
                          decoration: InputDecoration(
                            fillColor: cardColor.value,
                            filled: true,
                            hintText: "Enter your phone number",
                            hintStyle: TextStyle(color: placeholderColor, fontSize: 14, fontFamily: "Nunito Sans"),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: lightGrey.value),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: lightGrey.value),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(width: 1, color: primaryColor.value),
                              borderRadius: BorderRadius.circular(7),
                            ),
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
                                style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              ),
                            ),
                          )
                        : const SizedBox(height: 8),
                  ),
                ),

                const SizedBox(height: 16),

                // Village/City Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.profileVillageController,
                    headerText: "Village/City",
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: Icon(Icons.location_city_outlined, color: placeholderColor),
                    ),
                    hintText: "Enter your village or city",
                    hasHeader: true,
                    onChange: (val) {
                      if (controller.profileVillageError.value.isNotEmpty) {
                        controller.profileVillageError.value = '';
                      }
                    },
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
                                style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              ),
                            ),
                          )
                        : const SizedBox(height: 8),
                  ),
                ),

                const SizedBox(height: 16),

                // Country Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.profileCountryController,
                    headerText: "Country",
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: Icon(Icons.public_outlined, color: placeholderColor),
                    ),
                    hintText: "Enter your country",
                    hasHeader: true,
                    onChange: (val) {
                      if (controller.profileCountryError.value.isNotEmpty) {
                        controller.profileCountryError.value = '';
                      }
                    },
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
                                style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              ),
                            ),
                          )
                        : const SizedBox(height: 8),
                  ),
                ),

                const SizedBox(height: 16),

                // Home Address Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.profileAddressController,
                    headerText: "Home Address",
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: Icon(Icons.home_outlined, color: placeholderColor),
                    ),
                    hintText: "Enter your home address",
                    hasHeader: true,
                    onChange: (val) {
                      if (controller.profileAddressError.value.isNotEmpty) {
                        controller.profileAddressError.value = '';
                      }
                    },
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
                                style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              ),
                            ),
                          )
                        : const SizedBox(height: 8),
                  ),
                ),

                const SizedBox(height: 16),

                // Zipcode Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: InputFields(
                    textController: controller.profileZipcodeController,
                    headerText: "Zipcode",
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      child: Icon(Icons.markunread_mailbox_outlined, color: placeholderColor),
                    ),
                    hintText: "Enter your zipcode",
                    hasHeader: true,
                    onChange: (val) {
                      if (controller.profileZipcodeError.value.isNotEmpty) {
                        controller.profileZipcodeError.value = '';
                      }
                    },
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
                                style: TextStyle(color: errorTxtColor.value, fontSize: 14, fontFamily: "Nunito Sans"),
                              ),
                            ),
                          )
                        : const SizedBox(height: 8),
                  ),
                ),

                const SizedBox(height: 40),

                // Complete Profile Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Obx(
                    () => CustomButton(
                      title: controller.isLoading.value ? "Completing..." : "Complete Profile",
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
    );
  }
}
