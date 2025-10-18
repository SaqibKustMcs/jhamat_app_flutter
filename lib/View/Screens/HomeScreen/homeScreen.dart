import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/View/Screens/AllCategories/allCategories.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../Controller/appControllers.dart';
import '../../../Controllers/Shop/shop_controller.dart';
import '../../../Models/Shop/shop_model.dart';
import '../../Widgets/commonWidgets.dart';
import '../../Widgets/searchBar.dart';
import '../../Widgets/promotional_carousel.dart';
import '../../Widgets/shop_card.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isFavourite = false;
  List products = [
    {"pImage": "assets/images/mobile.svg", "name": "Mobiles"},
    {"pImage": "assets/images/watches.svg", "name": "Watches"},
    {"pImage": "assets/images/laptop.svg", "name": "Laptops"},
    {"pImage": "assets/images/vsSets.svg", "name": "VR Sets"},
    {"pImage": "assets/images/printers.svg", "name": "Printers"},
  ];
  List gridProducts = [
    {"pImage": "assets/images/img12.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isfav": false},
    {"pImage": "assets/images/img.png", "name": "Aestechic Mug - white variant", "price": "\$ 1199.99", "isfav": false},
    {"pImage": "assets/images/img12.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 193.99", "isfav": false},
    {"pImage": "assets/images/img12.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isfav": false},
    {"pImage": "assets/images/img.png", "name": "Aestechic Mug - white variant", "price": "\$ 9.99", "isfav": false},
    {"pImage": "assets/images/img.png", "name": "Aestechic Mug - white variant", "price": "\$ 9.99", "isfav": false},
  ];
  AppController appController = AppController();
  late ShopController shopController;

  @override
  void initState() {
    super.initState();
    // Initialize shop controller
    if (Get.isRegistered<ShopController>()) {
      shopController = Get.find<ShopController>();
    } else {
      shopController = Get.put(ShopController());
    }
    
    // Fetch all shops when home screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shopController.fetchAllShops();
    });
  }

  @override
  Widget build(BuildContext context) {
    var a = MediaQuery.of(context).size.width;
    print(a);
    return Obx(
      () => Scaffold(
        backgroundColor: Color(0xffFFFFFF),
        body: NotificationListener<OverscrollIndicatorNotification>(
          onNotification: (OverscrollIndicatorNotification? overscroll) {
            overscroll?.disallowIndicator();
            return true;
          },
          child: SafeArea(
            child: Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Delivery address",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                              ),
                              Row(
                                children: [
                                  SvgPicture.asset("assets/images/Group 19.svg", height: 11, width: 9),
                                  Container(
                                    width: 160,
                                    child: Text(
                                      "1901 Thornridge Cir. Shiloh, Hawaii 81063",
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                    ),
                                  ),
                                  Icon(Icons.keyboard_arrow_down_rounded, color: grey3.value),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                                child: Center(child: SvgPicture.asset("assets/images/bell.svg", height: 16, width: 14.4)),
                              ),
                              SizedBox(width: 8),
                              Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                                child: Center(child: SvgPicture.asset("assets/images/cart.svg", height: 16, width: 14.4)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                    SearchBarField(
                      hintText: "Search",
                      prefixIcon: Padding(padding: const EdgeInsets.all(15.0), child: SvgPicture.asset("assets/images/search.svg", height: 14, width: 14)),
                      suffixIcon: InkWell(
                        onTap: () {
                          CommonWidgets().bottomSheetSelectCategories(context);
                        },
                        child: Padding(padding: const EdgeInsets.only(top: 15, bottom: 15), child: SvgPicture.asset("assets/images/filter.svg", height: 13.09, width: 16)),
                      ),
                      headerText: '',
                      hasHeader: false,
                      onChange: () {},
                    ),
                    SizedBox(height: 24),

                    Expanded(
                      child: CustomScrollView(
                        shrinkWrap: true,
                        slivers: [
                          SliverList(
                            delegate: SliverChildListDelegate([
                              // Promotional Carousel Slider
                              const PromotionalCarousel(),
                              const SizedBox(height: 24),
                              
                              // Shops Section
                              _buildShopsSection(),
                              const SizedBox(height: 24),
                            ]),
                          ),
                          SliverList(
                            delegate: SliverChildListDelegate([
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Categories",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      appController.selectedBOttomTabIndex.value = 1;
                                      print(appController.selectedBOttomTabIndex.value);

                                      Get.to(() => AllCategories(backIcon: true), transition: Transition.rightToLeftWithFade);
                                    },
                                    child: Text(
                                      "View All",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              Column(
                                children: [
                                  Container(
                                    height: 88.76,
                                    width: MediaQuery.of(context).size.width,
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount: products.length,
                                      scrollDirection: Axis.horizontal,
                                      itemBuilder: (BuildContext context, int index) {
                                        return Padding(
                                          padding: index == 0 ? EdgeInsets.only(right: 12.0) : EdgeInsets.symmetric(horizontal: 12.0),
                                          child: Container(
                                            width: 56,
                                            child: Column(
                                              children: [
                                                Container(
                                                  height: 56,
                                                  width: 56,
                                                  padding: EdgeInsets.all(8),
                                                  decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
                                                  child: SvgPicture.asset("${products[index]['pImage']}", height: 26.82, width: 43.54),
                                                ),
                                                SizedBox(height: 12),
                                                Text(
                                                  "${products[index]["name"]}",
                                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Featured",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                      ),
                                      Text(
                                        "View All",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                            ]),
                          ),

                          SliverPadding(
                            padding: EdgeInsets.only(bottom: 30.0), // Adjust the bottom padding as needed
                            sliver: SliverGrid(
                              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 300, mainAxisExtent: 220, crossAxisSpacing: 9, mainAxisSpacing: 9),
                              delegate: SliverChildBuilderDelegate((BuildContext ctx, index) {
                                return Container(
                                  decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(6)),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          Container(
                                            height: 112.5,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.only(topRight: Radius.circular(6), topLeft: Radius.circular(6)),
                                            ),
                                            child: Image.asset("${gridProducts[index]['pImage']}", fit: BoxFit.fill),
                                          ),
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: InkWell(
                                              onTap: () {
                                                gridProducts[index]['isfav'] == false ? gridProducts[index]['isfav'] = true : gridProducts[index]['isfav'] = false;
                                                setState(() {});
                                              },
                                              child: Container(
                                                width: 24,
                                                height: 24.5,
                                                decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xffFFFFFF)),
                                                child: Center(
                                                  child: gridProducts[index]['isfav'] == true
                                                      ? SvgPicture.asset("assets/images/redheart.svg")
                                                      : SvgPicture.asset("assets/images/Heart.svg"),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(13.0),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    "${gridProducts[index]["name"]}",
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xff393F42)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  "${gridProducts[index]['price']}",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xff393F42)),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 11),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Container(
                                                    height: 31,
                                                    width: MediaQuery.of(context).size.width * 0.35,
                                                    decoration: BoxDecoration(color: primaryColor.value, borderRadius: BorderRadius.circular(4)),
                                                    child: Center(
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Container(height: 112, child: SvgPicture.asset("assets/images/Group 8.svg")),
                                                          SizedBox(width: 5),
                                                          Text(
                                                            "Add to cart",
                                                            textAlign: TextAlign.center,
                                                            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xffFFFFFF)),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }, childCount: gridProducts.length),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build shops section with horizontal ListView
  Widget _buildShopsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Featured Shops",
              style: TextStyle(
                fontSize: 20,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            Text(
              "View All",
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w400,
                color: primaryColor.value,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        
        // Shops List
        Obx(() {
          if (shopController.isLoading.value) {
            return _buildShopsLoadingState();
          } else if (shopController.allShops.isEmpty) {
            return _buildShopsEmptyState();
          } else {
            return _buildShopsList();
          }
        }),
      ],
    );
  }

  /// Build loading state for shops
  Widget _buildShopsLoadingState() {
    return Skeletonizer(
      enabled: true,
      child: Container(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (context, index) {
            return ShopCard(
              shop: ShopModel(
                id: 'loading_$index',
                shopName: 'Loading Shop',
                description: 'Loading description',
                profileImage: '',
                isVerified: false,
              ),
              width: 160,
              height: 200,
            );
          },
        ),
      ),
    );
  }

  /// Build empty state for shops
  Widget _buildShopsEmptyState() {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: lightGrey.value,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store_outlined,
              size: 40,
              color: grey2.value,
            ),
            SizedBox(height: 8),
            Text(
              'No shops available',
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w500,
                color: grey2.value,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build shops list
  Widget _buildShopsList() {
    return Container(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: shopController.allShops.length,
        itemBuilder: (context, index) {
          final shop = shopController.allShops[index];
          return ShopCard(
            shop: shop,
            width: 160,
            height: 200,
          );
        },
      ),
    );
  }
}
