import 'dart:ui' as BorderType;

import 'package:cloth_shop_flutter/View/Screens/Checkout/checkout.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

import '../../../Constants/colors.dart';

class MyCart extends StatefulWidget {
  const MyCart({super.key});

  @override
  State<MyCart> createState() => _MyCartState();
}

class _MyCartState extends State<MyCart> {
  bool checkValue = true;
  List cartProducts = [
    {"image": "assets/images/cart11.png", "name": "Lather Strips WatchMonitor LG 22”inc 4K 120Fps", "price": "\$ 199.99", "isCheck": true},
    {"image": "assets/images/cart12.png", "name": "Perfume", "price": "\$ 199.99", "isCheck": false},

    {"image": "assets/images/cart13.png", "name": "Nike Custom Shoes", "price": "\$ 199.99", "isCheck": true},
    {"image": "assets/images/cart14.png", "name": "Wireless Headphone", "price": "\$ 199.99", "isCheck": false},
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
                      "My Cart",
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    SizedBox(width: 50),
                  ],
                ),
                SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: cartProducts.length,
                    itemBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Container(
                          decoration: BoxDecoration(color: Color(0xFFFFC0B3), borderRadius: BorderRadius.circular(12)),
                          child: Slidable(
                            closeOnScroll: true,

                            // Specify a key if the Slidable is dismissible.
                            key: const ValueKey(0),

                            // The start action pane is the one at the left or the top side.

                            // The end action pane is the one at the right or the bottom side.
                            endActionPane: ActionPane(
                              motion: ScrollMotion(),
                              children: [
                                SlidableAction(
                                  autoClose: true,
                                  spacing: 10,
                                  padding: EdgeInsets.zero,
                                  onPressed: null,
                                  borderRadius: BorderRadius.circular(8),
                                  backgroundColor: Color(0xFFFFC0B3),
                                  foregroundColor: primaryColor.value,
                                  icon: Icons.delete_outlined,
                                ),
                              ],
                            ),

                            // The child of the Slidable is what the user sees when the
                            // component is not dragged.
                            child: Container(
                              height: 104,
                              width: MediaQuery.of(context).size.width,
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          cartProducts[index]["isCheck"] == true ? cartProducts[index]["isCheck"] = false : cartProducts[index]["isCheck"] = true;
                                          setState(() {});
                                        },
                                        child: Container(
                                          height: 24,
                                          width: 24,
                                          decoration: BoxDecoration(
                                            color: cartProducts[index]["isCheck"] == true ? primaryColor.value : grey2.value,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Center(child: Icon(Icons.check, size: 15, color: Color(0xffFFFFFF))),
                                        ),
                                      ),
                                      // Checkbox(value: checkValue, onChanged: (value){
                                      //   checkValue=value!;
                                      //
                                      // }),
                                      SizedBox(width: 12),
                                      Container(
                                        height: 72,
                                        width: 72,
                                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                                        child: Image.asset("${cartProducts[index]["image"]}"),
                                      ),
                                      SizedBox(width: 12),

                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 90,
                                            child: Text(
                                              "${cartProducts[index]["name"]}",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            "\$199.99",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Container(
                                    height: 36,
                                    width: 72,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.transparent),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: [
                                        Container(
                                          height: 20,
                                          width: 20,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(width: 1, color: primaryColor.value),
                                            color: background.value,
                                          ),
                                          child: Center(child: Icon(CupertinoIcons.minus, size: 10, color: primaryColor.value)),
                                        ),
                                        Text(
                                          "01",
                                          textAlign: TextAlign.start,

                                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xff000000)),
                                        ),
                                        Container(
                                          height: 20,
                                          width: 20,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(width: 1, color: primaryColor.value),
                                            color: primaryColor.value,
                                          ),
                                          child: Center(child: Icon(CupertinoIcons.add, size: 10, color: background.value)),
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
                  ),
                ),
                Container(
                  height: 415,
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      DottedBorder(
                        options: CircularDottedBorderOptions(color: primaryColor.value),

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
                      SizedBox(height: 24),
                      Divider(height: 1, color: lightGrey.value, thickness: 1),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Amount",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 459.39",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Delivery Fee",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 10.00",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Discount",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 46.50",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      DottedLine(dashColor: grey2.value),

                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total Amount",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 422.89",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      InkWell(
                        onTap: () {
                          Get.to(() => Checkout(), transition: Transition.rightToLeftWithFade);
                        },
                        child: Container(
                          height: 56,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: primaryColor.value),
                          child: Center(
                            child: Text(
                              "Check Out",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: lightGrey.value),
                            ),
                          ),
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
    );
  }
}
