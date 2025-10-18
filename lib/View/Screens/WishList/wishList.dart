import 'package:cloth_shop_flutter/View/Screens/MyCart/myCart.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../Constants/colors.dart';

class WishList extends StatefulWidget {
  const WishList({super.key});

  @override
  State<WishList> createState() => _WishListState();
}

class _WishListState extends State<WishList> {
  List cartProducts = [
    {"image": "assets/images/cart11.png", "name": "Lather Strips WatchMonitor LG 22”inc 4K 120Fps", "price": "\$ 169.99", "isCheck": true},
    {"image": "assets/images/cart12.png", "name": "Perfume", "price": "\$ 19.99", "isCheck": false},

    {"image": "assets/images/cart13.png", "name": "Nike Custom Shoes", "price": "\$ 390.99", "isCheck": true},
    {"image": "assets/images/cart13.png", "name": "Nike Custom Shoes", "price": "\$ 189.99", "isCheck": true},
    {"image": "assets/images/cart14.png", "name": "Wireless Headphone", "price": "\$ 299.99", "isCheck": false},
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
                  "hj" == "lkkk"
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
                    "Wishlist",
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                  SizedBox(width: 40),
                ],
              ),
              SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: cartProducts.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        height: 104,
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value),
                        child: Row(
                          children: [
                            SvgPicture.asset("assets/images/redheart.svg", height: 25.4, width: 24),
                            SizedBox(width: 12),
                            Container(
                              height: 72,
                              width: 72,
                              decoration: BoxDecoration(color: grey2.value, borderRadius: BorderRadius.circular(12)),
                              child: Image.asset("${cartProducts[index]['image']}", fit: BoxFit.fill),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "${cartProducts[index]['name']}",
                                      textAlign: TextAlign.start,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xff393F42)),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      "${cartProducts[index]['price']}",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xff393F42)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 4),

                            InkWell(
                              onTap: () {
                                Get.to(() => MyCart(), transition: Transition.rightToLeftWithFade);
                              },
                              child: Container(
                                height: 32,
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: primaryColor.value, borderRadius: BorderRadius.circular(4)),
                                child: Center(
                                  child: Text(
                                    "Move to cart",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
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
              ),
              SizedBox(height: 24),
              DottedBorder(
                // borderType: BorderType.RRect,
                //
                // color: primaryColor.value,
                // strokeWidth: 1,
                //
                // radius: Radius.circular(8),
                child: ClipRect(
                  // clipBehavior: Clip.hardEdge,
                  // borderRadius: BorderRadius.all(Radius.circular(12)),
                  child: Container(
                    height: 56,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: primaryColor.value, size: 20),
                        Text(
                          " Add more items",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }
}
