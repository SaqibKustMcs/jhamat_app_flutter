import 'package:cloth_shop_flutter/View/Screens/ProductDetail/productdetail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../Constants/colors.dart';
import '../../Widgets/commonWidgets.dart';
import '../../Widgets/searchBar.dart';

class Category extends StatefulWidget {
  const Category({super.key});

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  var selectedIndex = 0;
  List tabs = ["All Watches", "Men Watches", "Luxury Watches", "Women Watches"];
  List gridProducts = [
    {"pImage": "assets/images/w1.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isfav": false},
    {"pImage": "assets/images/w2.png", "name": "Aestechic Mug - white variant", "price": "\$ 1199.99", "isfav": false},
    {"pImage": "assets/images/w3.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 193.99", "isfav": false},
    {"pImage": "assets/images/w4.png", "name": "Monitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isfav": false},
    {"pImage": "assets/images/w5.png", "name": "Aestechic Mug - white variant", "price": "\$ 9.99", "isfav": false},
    {"pImage": "assets/images/w6.png", "name": "Aestechic Mug - white variant", "price": "\$ 9.99", "isfav": false},
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            children: [
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back, color: grey3.value),
                    ),
                  ),
                  Text(
                    "Watches",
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
                  child: Padding(padding: const EdgeInsets.only(top: 15, bottom: 15), child: SvgPicture.asset("assets/images/filter.svg", height: 13.09, width: 16)),
                ),
                headerText: '',
                hasHeader: false,
                onChange: () {},
              ),
              SizedBox(height: 24),
              Container(
                height: 35,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: tabs.length,
                  itemBuilder: (BuildContext context, int index) {
                    return InkWell(
                      onTap: () {
                        selectedIndex = index;
                        setState(() {});
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Container(
                          height: 32,
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(color: selectedIndex == index ? primaryColor.value : lightGrey.value, borderRadius: BorderRadius.circular(6)),
                          child: Center(
                            child: Text(
                              "${tabs[index]}",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: "Nunito Sans",
                                fontWeight: FontWeight.w400,
                                color: selectedIndex == index ? background.value : grey3.value,
                              ),
                            ),
                          ),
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
                    "New arrivals",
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

              SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.only(bottom: 30),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(mainAxisExtent: 255, crossAxisCount: 2, mainAxisSpacing: 8, crossAxisSpacing: 8),
                  itemBuilder: (BuildContext context, int index) {
                    // Adjust vertical position of the second column
                    double offsetY = index % 2 == 0 ? 0 : 20.0;

                    return Transform.translate(
                      offset: Offset(0, offsetY),
                      child: InkWell(
                        onTap: () {
                          print("234567890");
                          Get.to(() => ProductDetail(), transition: Transition.rightToLeftWithFade);
                        },
                        child: Padding(
                          padding: EdgeInsets.only(top: 0.0),
                          child: Container(
                            decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(6)),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      height: 190.5,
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
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  itemCount: gridProducts.length,
                ),
              ),

              // Expanded(
              //     child: GridView.custom(
              //       padding: EdgeInsets.symmetric(),
              //
              //
              //
              //   gridDelegate: SliverWovenGridDelegate.count(
              //
              //     crossAxisCount: 2,
              //     tileBottomSpace:65,
              //     mainAxisSpacing: 8,
              //     crossAxisSpacing: 8,
              //     pattern: [
              //       WovenGridTile(
              //         6/ 8,
              //         crossAxisRatio: 1,
              //
              //
              //
              //       ),
              //
              //       WovenGridTile( 6/ 8,
              //       crossAxisRatio: 1,
              //         alignment: AlignmentDirectional.bottomEnd
              //       ),
              //
              //
              //     ],
              //   ),
              //
              //
              //   childrenDelegate: SliverChildBuilderDelegate(
              //           childCount: gridProducts.length,
              //           (context, index) =>
              //
              //
              //       InkWell(
              //         onTap: (){
              //           print("234567890");
              //           Get.to(()=>ProductDetail(),transition: Transition.rightToLeftWithFade);
              //
              //         },
              //         child: Padding(
              //           padding:  EdgeInsets.only(top: 18.0),
              //           child: Container(
              //             decoration: BoxDecoration(
              //                 color: lightGrey.value,
              //                 borderRadius: BorderRadius.circular(6)),
              //             child: Column(
              //               mainAxisAlignment: MainAxisAlignment.start,
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               children: [
              //                 Stack(
              //                   children: [
              //                     Container(
              //                         height: 190.5,
              //                         decoration: BoxDecoration(
              //                             borderRadius: BorderRadius.only(
              //                                 topRight: Radius.circular(6),
              //                                 topLeft: Radius.circular(6))),
              //                         child: Image.asset(
              //                           "${gridProducts[index]['pImage']}",
              //                           fit: BoxFit.fill,
              //                         )),
              //                     Positioned(
              //                         top: 10,
              //                         right: 10,
              //                         child: InkWell(
              //                           onTap: () {
              //                             gridProducts[index]['isfav'] == false
              //                                 ? gridProducts[index]['isfav'] = true
              //                                 : gridProducts[index]['isfav'] =
              //                                     false;
              //                             setState(() {});
              //                           },
              //                           child: Container(
              //                             width: 24,
              //                             height: 24.5,
              //                             decoration: BoxDecoration(
              //                                 shape: BoxShape.circle,
              //                                 color: Color(0xffFFFFFF)),
              //                             child: Center(
              //                               child: gridProducts[index]['isfav'] ==
              //                                       true
              //                                   ? SvgPicture.asset(
              //                                       "assets/images/redheart.svg")
              //                                   : SvgPicture.asset(
              //                                       "assets/images/Heart.svg"),
              //                             ),
              //                           ),
              //                         ))
              //                   ],
              //                 ),
              //                 Padding(
              //                   padding: const EdgeInsets.all(13.0),
              //                   child: Column(
              //                     children: [
              //                       Row(
              //                         children: [
              //                           Flexible(
              //                             child:
              //                                 Text("${gridProducts[index]["name"]}",
              //                                     maxLines: 1,
              //                                     overflow: TextOverflow.ellipsis,
              //                                     textAlign: TextAlign.center,
              //                                     style: TextStyle(
              //                                       fontSize: 12,
              //                                       fontFamily: "Nunito Sans",
              //                                       fontWeight: FontWeight.w400,
              //                                       color: Color(0xff393F42),
              //                                     )),
              //                           ),
              //                         ],
              //                       ),
              //                       Row(
              //                         children: [
              //                           Text("${gridProducts[index]['price']}",
              //                               textAlign: TextAlign.center,
              //                               style: TextStyle(
              //                                 fontSize: 14,
              //                                 fontFamily: "Nunito Sans",
              //                                 fontWeight: FontWeight.w600,
              //                                 color: Color(0xff393F42),
              //                               )),
              //                         ],
              //                       ),
              //
              //                     ],
              //                   ),
              //                 )
              //               ],
              //             ),
              //           ),
              //         ),
              //       )),
              // ))
            ],
          ),
        ),
      ),
    );
  }
}
