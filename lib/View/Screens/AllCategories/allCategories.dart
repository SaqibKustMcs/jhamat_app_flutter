import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/View/Screens/Category/category.dart';
import 'package:cloth_shop_flutter/View/Widgets/commonWidgets.dart' show CommonWidgets;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../Widgets/inputFields.dart';
import '../../Widgets/searchBar.dart';

class AllCategories extends StatelessWidget {
  var backIcon;
  AllCategories({super.key, this.backIcon});

  List products = [
    {"pImage": "assets/images/mobile.svg", "name": "Mobiles"},
    {"pImage": "assets/images/watches.svg", "name": "Watches"},
    {"pImage": "assets/images/laptop.svg", "name": "Laptops"},
    {"pImage": "assets/images/vsSets.svg", "name": "VR Sets"},
    {"pImage": "assets/images/printers.svg", "name": "Printers"},
    {"pImage": "assets/images/wirelesss.svg", "name": "Wireless Charger"},
    {"pImage": "assets/images/speaker.svg", "name": "Speaker"},
    {"pImage": "assets/images/pc.svg", "name": "PC"},
    {"pImage": "assets/images/modem.svg", "name": "Modem"},
    {"pImage": "assets/images/tablets.svg", "name": "Tablets"},
    {"pImage": "assets/images/iPad.svg", "name": "iPad"},
    {"pImage": "assets/images/healthwatch.svg", "name": "Health Watch"},
    {"pImage": "assets/images/tablets.svg", "name": "Tablets"},
    {"pImage": "assets/images/iPad.svg", "name": "iPad"},
    {"pImage": "assets/images/healthwatch.svg", "name": "Health Watch"},
  ];
  List filters = [
    {"name": "All Results", "isCheck": true},
    {"name": "Consumer Electronics", "isCheck": true},
    {"name": "Earphone & Headphone", "isCheck": false},
    {"name": "Bluetooth", "isCheck": false},
    {"name": "Smart Watches", "isCheck": false},
    {"name": "Luxury Watches", "isCheck": false},
    {"name": "Samsung", "isCheck": true},
    {"name": "Laptops", "isCheck": false},
    {"name": "Men Shoe", "isCheck": false},
    {"name": "Women Jewellery", "isCheck": false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: (OverscrollIndicatorNotification? overscroll) {
          overscroll!.disallowIndicator();
          return true;
        },
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    backIcon == true
                        ? InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                              child: Icon(Icons.arrow_back, color: grey3.value),
                            ),
                          )
                        : SizedBox(width: 50),
                    Text(
                      "Categories",
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    SizedBox(width: 40),
                  ],
                ),
                SizedBox(height: 24),
                SearchBarField(
                  hintText: "Search",
                  prefixIcon: Padding(padding: const EdgeInsets.all(15.0), child: SvgPicture.asset("assets/images/search.svg", height: 14, width: 14)),
                  suffixIcon: InkWell(
                    onTap: () {
                      CommonWidgets().bottomSheetSelectCategories(context);
                    },
                    child: Padding(padding: const EdgeInsets.only(top: 14, bottom: 14), child: SvgPicture.asset("assets/images/filter.svg", height: 13.09, width: 16)),
                  ),
                  headerText: '',
                  hasHeader: false,
                  onChange: () {},
                ),
                SizedBox(height: 24),
                Expanded(
                  child: Container(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 100,
                        mainAxisExtent: 130,
                        // childAspectRatio: 2 / 4,
                        crossAxisSpacing: 19,
                        mainAxisSpacing: 18,
                      ),
                      itemCount: products.length,
                      itemBuilder: (BuildContext ctx, index) {
                        return InkWell(
                          onTap: () {
                            Get.to(() => Category(), transition: Transition.rightToLeftWithFade);
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                height: 102,
                                width: 102,
                                padding: EdgeInsets.all(18),
                                decoration: BoxDecoration(shape: BoxShape.circle, color: lightGrey.value),
                                child: SvgPicture.asset("${products[index]['pImage']}", height: 26.82, width: 43.54),
                              ),
                              SizedBox(height: 7),
                              Text(
                                "${products[index]['name']}",
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
