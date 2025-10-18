import 'package:cloth_shop_flutter/View/Screens/TraceOrder/traceOrder.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Constants/colors.dart';
import '../../Widgets/customButton/custombutton.dart';

class OrderDetail extends StatelessWidget {
  String orderId;
  OrderDetail({super.key, required this.orderId});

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
                    "${orderId}",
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
                child: Container(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          height: 203,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Color(0xffD9D9D9)),
                          child: Image.asset('assets/images/Rectangle 1393.png', fit: BoxFit.fill),
                        ),
                        Container(
                          height: 12,
                          width: MediaQuery.of(context).size.width * 0.7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(bottomRight: Radius.circular(16), bottomLeft: Radius.circular(16)),
                            color: grey3.value.withOpacity(0.6),
                          ),
                        ),
                        Container(
                          height: 12,
                          width: MediaQuery.of(context).size.width * 0.5,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(bottomRight: Radius.circular(16), bottomLeft: Radius.circular(16)),
                            color: lightGrey.value,
                          ),
                        ),
                        SizedBox(height: 27),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Smart Watch",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                            ),
                            Container(
                              height: 24,
                              width: 91,
                              decoration: BoxDecoration(color: darkGrey.value, borderRadius: BorderRadius.circular(4)),
                              child: Center(
                                child: Text(
                                  "Smart Watch",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        Row(
                          children: [
                            Text(
                              "Order placed on: ",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                            ),
                            Text(
                              "19 Aug, 2023, 16:45:27",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                "Lorem ipsum dolor sit amet consectetur. Urna fringilla a amet aliquam odio ut pretium. Praesent viverra habitant velit mattis in sodales cursus facilisi aliquet. ",
                                textAlign: TextAlign.start,
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Divider(height: 1, color: lightGrey.value, thickness: 2),
                        SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Reviews",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  "(130)",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Icon(Icons.star, size: 18, color: Color(0xffEDB539)),
                                SizedBox(width: 6),
                                Text(
                                  "4.8 / 5.0",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Divider(height: 1, color: lightGrey.value, thickness: 2),
                        SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(height: 16, width: 25.8, child: Image.asset("assets/images/masterCard.png")),
                                SizedBox(width: 6),
                                Text(
                                  "89** **** **** 1234",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  "\$ 37.99",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Divider(height: 1, color: lightGrey.value, thickness: 2),
                        SizedBox(height: 24),
                        Container(
                          height: 130,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
                          child: Image.asset("assets/images/Mask group.png"),
                        ),
                        SizedBox(height: 8),
                        Container(
                          height: 64,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: darkGrey.value,
                            border: Border.all(width: 1, color: lightGrey.value),
                          ),
                          child: Center(
                            child: Text(
                              "8502 Preston Rd. Inglewood, Maine 98380",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                            ),
                          ),
                        ),
                        SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Order summary",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Container(
                          width: MediaQuery.of(context).size.width,
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(width: 1, color: lightGrey.value),
                          ),

                          child: Column(
                            children: [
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
                            ],
                          ),
                        ),
                        SizedBox(height: 24),

                        CustomButton(
                          onTap: () {
                            Get.to(() => Traceorder(), transition: Transition.rightToLeftWithFade);

                            // CommonWidgets().paymentSuccessBottomSheet(context);
                          },
                          title: "Trace order",
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
